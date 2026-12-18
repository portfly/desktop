#include "mini_panel.h"

#include <fcntl.h>
#include <gtk/gtk.h>
#include <sys/socket.h>
#include <unistd.h>

#include <cerrno>
#include <csignal>
#include <cstring>

const char kMiniPanelArgument[] = "--mini-panel";

namespace {

constexpr char kChannel[] = "portfly/mini";
constexpr int kPipeFd = 3;
constexpr int kMargin = 24;
constexpr guint kBoundsDelayMs = 400;

}

typedef void (*LineHandler)(gpointer data, const gchar* method, FlValue* args);
typedef void (*HangupHandler)(gpointer data);

typedef struct {
  int fd;
  GIOChannel* io;
  guint watch;
  FlJsonMessageCodec* json;
  LineHandler on_line;
  HangupHandler on_hangup;
  gpointer data;
} Pipe;

static void pipe_send(Pipe* pipe, const gchar* method, FlValue* args) {
  if (pipe->fd < 0) return;
  g_autoptr(FlValue) message = fl_value_new_map();
  fl_value_set_string_take(message, "m", fl_value_new_string(method));
  if (args != nullptr) fl_value_set_string(message, "a", args);
  g_autoptr(GError) error = nullptr;
  g_autofree gchar* text =
      fl_json_message_codec_encode(pipe->json, message, &error);
  if (text == nullptr) return;
  g_autofree gchar* line = g_strconcat(text, "\n", nullptr);
  const gchar* cursor = line;
  gsize left = strlen(line);
  while (left > 0) {
    const ssize_t written = write(pipe->fd, cursor, left);
    if (written < 0 && errno == EINTR) continue;
    if (written <= 0) return;
    cursor += written;
    left -= static_cast<gsize>(written);
  }
}

static gboolean pipe_read(GIOChannel* io, GIOCondition condition,
                          gpointer data) {
  Pipe* pipe = static_cast<Pipe*>(data);
  if (condition & G_IO_IN) {
    gchar* line = nullptr;
    gsize length = 0;
    GIOStatus status = G_IO_STATUS_NORMAL;
    do {
      status = g_io_channel_read_line(io, &line, &length, nullptr, nullptr);
      if (status == G_IO_STATUS_NORMAL && line != nullptr) {
        g_strstrip(line);
        g_autoptr(FlValue) message =
            fl_json_message_codec_decode(pipe->json, line, nullptr);
        g_free(line);
        line = nullptr;
        if (message == nullptr ||
            fl_value_get_type(message) != FL_VALUE_TYPE_MAP) {
          continue;
        }
        FlValue* method = fl_value_lookup_string(message, "m");
        if (method == nullptr ||
            fl_value_get_type(method) != FL_VALUE_TYPE_STRING) {
          continue;
        }
        pipe->on_line(pipe->data, fl_value_get_string(method),
                      fl_value_lookup_string(message, "a"));
        if (pipe->watch == 0) return G_SOURCE_REMOVE;
      }
    } while (status == G_IO_STATUS_NORMAL &&
             g_io_channel_get_buffer_condition(io) & G_IO_IN);
    if (status != G_IO_STATUS_EOF && status != G_IO_STATUS_ERROR) {
      return G_SOURCE_CONTINUE;
    }
  } else if (!(condition & (G_IO_HUP | G_IO_ERR))) {
    return G_SOURCE_CONTINUE;
  }
  pipe->watch = 0;
  pipe->on_hangup(pipe->data);
  return G_SOURCE_REMOVE;
}

static void pipe_open(Pipe* pipe, int fd, LineHandler on_line,
                      HangupHandler on_hangup, gpointer data) {
  pipe->fd = fd;
  pipe->json = fl_json_message_codec_new();
  pipe->on_line = on_line;
  pipe->on_hangup = on_hangup;
  pipe->data = data;
  pipe->io = g_io_channel_unix_new(fd);
  g_io_channel_set_encoding(pipe->io, nullptr, nullptr);
  pipe->watch = g_io_add_watch(
      pipe->io, static_cast<GIOCondition>(G_IO_IN | G_IO_HUP | G_IO_ERR),
      pipe_read, pipe);
}

static void pipe_close(Pipe* pipe) {
  if (pipe->watch != 0) {
    g_source_remove(pipe->watch);
    pipe->watch = 0;
  }
  if (pipe->io != nullptr) {
    g_io_channel_shutdown(pipe->io, FALSE, nullptr);
    g_io_channel_unref(pipe->io);
    pipe->io = nullptr;
  }
  if (pipe->fd >= 0) {
    close(pipe->fd);
    pipe->fd = -1;
  }
  g_clear_object(&pipe->json);
}

struct _MiniPanel {
  FlMethodChannel* main;
  GSubprocess* child;
  GCancellable* cancel;
  Pipe pipe;
  gboolean closing;
};

static void host_stop(MiniPanel* self, gboolean notify) {
  pipe_close(&self->pipe);
  if (self->cancel != nullptr) {
    g_cancellable_cancel(self->cancel);
    g_clear_object(&self->cancel);
  }
  if (self->child != nullptr) {
    if (self->closing) {
      g_subprocess_send_signal(self->child, SIGTERM);
    } else {
      g_subprocess_force_exit(self->child);
    }
    g_clear_object(&self->child);
  }
  self->closing = FALSE;
  if (notify) {
    fl_method_channel_invoke_method(self->main, "closed", nullptr, nullptr,
                                    nullptr, nullptr);
  }
}

static void host_line(gpointer data, const gchar* method, FlValue* args) {
  MiniPanel* self = static_cast<MiniPanel*>(data);
  if (g_strcmp0(method, "post") == 0 || g_strcmp0(method, "bounds") == 0) {
    fl_method_channel_invoke_method(self->main, method, args, nullptr, nullptr,
                                    nullptr);
  } else if (g_strcmp0(method, "closed") == 0) {
    self->closing = TRUE;
    host_stop(self, TRUE);
  }
}

static void host_hangup(gpointer data) {
  MiniPanel* self = static_cast<MiniPanel*>(data);
  const gboolean notify = !self->closing;
  host_stop(self, notify);
}

static gboolean host_spawn(MiniPanel* self) {
  int fds[2] = {-1, -1};
  if (socketpair(AF_UNIX, SOCK_STREAM | SOCK_CLOEXEC, 0, fds) != 0) {
    return FALSE;
  }
  g_autofree gchar* exe = g_file_read_link("/proc/self/exe", nullptr);
  if (exe == nullptr) {
    close(fds[0]);
    close(fds[1]);
    return FALSE;
  }
  g_autoptr(GSubprocessLauncher) launcher =
      g_subprocess_launcher_new(G_SUBPROCESS_FLAGS_STDIN_INHERIT);
  g_subprocess_launcher_unsetenv(launcher, "GDK_BACKEND");
  g_subprocess_launcher_take_fd(launcher, fds[1], kPipeFd);
  g_autoptr(GError) error = nullptr;
  self->child = g_subprocess_launcher_spawn(launcher, &error, exe,
                                            kMiniPanelArgument, nullptr);
  if (self->child == nullptr) {
    g_warning("Timer panel: %s", error->message);
    close(fds[0]);
    return FALSE;
  }
  pipe_open(&self->pipe, fds[0], host_line, host_hangup, self);
  return TRUE;
}

static void main_method_cb(FlMethodChannel* channel, FlMethodCall* call,
                           gpointer data) {
  MiniPanel* self = static_cast<MiniPanel*>(data);
  const gchar* method = fl_method_call_get_name(call);
  FlValue* args = fl_method_call_get_args(call);
  g_autoptr(FlMethodResponse) response =
      FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
  if (g_strcmp0(method, "open") == 0) {
    if (self->child == nullptr && !host_spawn(self)) {
      host_stop(self, TRUE);
    } else {
      self->closing = FALSE;
      pipe_send(&self->pipe, "open", args);
    }
  } else if (g_strcmp0(method, "close") == 0) {
    if (self->child != nullptr) {
      self->closing = TRUE;
      pipe_send(&self->pipe, "close", nullptr);
    }
  } else if (g_strcmp0(method, "post") == 0) {
    pipe_send(&self->pipe, "post", args);
  } else {
    g_clear_object(&response);
    response = FL_METHOD_RESPONSE(fl_method_not_implemented_response_new());
  }
  fl_method_call_respond(call, response, nullptr);
}

MiniPanel* mini_panel_new(FlBinaryMessenger* messenger) {
  MiniPanel* self = g_new0(MiniPanel, 1);
  self->pipe.fd = -1;
  g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
  self->main = fl_method_channel_new(messenger, kChannel, FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(self->main, main_method_cb, self,
                                            nullptr);
  return self;
}

void mini_panel_free(MiniPanel* self) {
  if (self == nullptr) return;
  self->closing = TRUE;
  host_stop(self, FALSE);
  fl_method_channel_set_method_call_handler(self->main, nullptr, nullptr,
                                            nullptr);
  g_clear_object(&self->main);
  g_free(self);
}

typedef struct {
  Pipe pipe;
  FlMethodChannel* channel;
  GtkWindow* window;
  FlView* view;
  guint bounds_timer;
  int min_width;
  int min_height;
  int max_width;
  int max_height;
} Panel;

static double read_number(FlValue* map, const gchar* key, double fallback) {
  if (map == nullptr || fl_value_get_type(map) != FL_VALUE_TYPE_MAP) {
    return fallback;
  }
  FlValue* value = fl_value_lookup_string(map, key);
  if (value == nullptr) return fallback;
  switch (fl_value_get_type(value)) {
    case FL_VALUE_TYPE_INT:
      return static_cast<double>(fl_value_get_int(value));
    case FL_VALUE_TYPE_FLOAT:
      return fl_value_get_float(value);
    default:
      return fallback;
  }
}

static FlValue* read_map(FlValue* map, const gchar* key) {
  if (map == nullptr || fl_value_get_type(map) != FL_VALUE_TYPE_MAP) {
    return nullptr;
  }
  FlValue* value = fl_value_lookup_string(map, key);
  return value != nullptr && fl_value_get_type(value) == FL_VALUE_TYPE_MAP
             ? value
             : nullptr;
}

static void panel_quit(Panel* self, gboolean notify) {
  if (notify) pipe_send(&self->pipe, "closed", nullptr);
  gtk_main_quit();
}

static gboolean report_bounds(gpointer data) {
  Panel* self = static_cast<Panel*>(data);
  self->bounds_timer = 0;
  if (self->window == nullptr) return G_SOURCE_REMOVE;
  gint x = 0, y = 0, width = 0, height = 0;
  gtk_window_get_position(self->window, &x, &y);
  gtk_window_get_size(self->window, &width, &height);
  g_autoptr(FlValue) bounds = fl_value_new_map();
  fl_value_set_string_take(bounds, "x", fl_value_new_int(x));
  fl_value_set_string_take(bounds, "y", fl_value_new_int(y));
  fl_value_set_string_take(bounds, "width", fl_value_new_int(width));
  fl_value_set_string_take(bounds, "height", fl_value_new_int(height));
  pipe_send(&self->pipe, "bounds", bounds);
  return G_SOURCE_REMOVE;
}

static gboolean on_configure(GtkWidget* widget, GdkEvent* event,
                             gpointer data) {
  Panel* self = static_cast<Panel*>(data);
  if (self->bounds_timer != 0) g_source_remove(self->bounds_timer);
  self->bounds_timer = g_timeout_add(kBoundsDelayMs, report_bounds, self);
  return FALSE;
}

static gboolean on_delete(GtkWidget* widget, GdkEvent* event, gpointer data) {
  panel_quit(static_cast<Panel*>(data), TRUE);
  return TRUE;
}

static void on_first_frame(gpointer data, FlView* view) {
  Panel* self = static_cast<Panel*>(data);
  if (self->window != nullptr) gtk_widget_show(GTK_WIDGET(self->window));
}

static void release_pointer(GdkDevice* pointer) {
  gint x = 0, y = 0;
  GdkWindow* target = gdk_device_get_window_at_position(pointer, &x, &y);
  if (target == nullptr) return;
  GdkEvent* event = gdk_event_new(GDK_BUTTON_RELEASE);
  event->button.window = GDK_WINDOW(g_object_ref(target));
  event->button.send_event = TRUE;
  event->button.time = GDK_CURRENT_TIME;
  event->button.button = 1;
  event->button.x = x;
  event->button.y = y;
  gdk_event_set_device(event, pointer);
  gtk_main_do_event(event);
  gdk_event_free(event);
}

static void begin_drag(Panel* self, gboolean resize, gboolean rtl) {
  GdkDisplay* display = gtk_widget_get_display(GTK_WIDGET(self->window));
  GdkDevice* pointer =
      gdk_seat_get_pointer(gdk_display_get_default_seat(display));
  GdkModifierType mask = static_cast<GdkModifierType>(0);
  gdk_device_get_state(pointer, gtk_widget_get_window(GTK_WIDGET(self->window)),
                       nullptr, &mask);
  if ((mask & GDK_BUTTON1_MASK) == 0) return;
  gint x = 0, y = 0;
  gdk_device_get_position(pointer, nullptr, &x, &y);
  if (resize) {
    gtk_window_begin_resize_drag(
        self->window,
        rtl ? GDK_WINDOW_EDGE_SOUTH_WEST : GDK_WINDOW_EDGE_SOUTH_EAST, 1, x, y,
        GDK_CURRENT_TIME);
  } else {
    gtk_window_begin_move_drag(self->window, 1, x, y, GDK_CURRENT_TIME);
  }
  release_pointer(pointer);
}

static void panel_method_cb(FlMethodChannel* channel, FlMethodCall* call,
                            gpointer data) {
  Panel* self = static_cast<Panel*>(data);
  const gchar* method = fl_method_call_get_name(call);
  FlValue* args = fl_method_call_get_args(call);
  g_autoptr(FlMethodResponse) response = nullptr;
  if (g_strcmp0(method, "post") == 0) {
    pipe_send(&self->pipe, "post", args);
    response = FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
  } else if ((g_strcmp0(method, "drag") == 0 ||
              g_strcmp0(method, "resize") == 0) &&
             self->window != nullptr) {
    const gboolean rtl = args != nullptr &&
                         fl_value_get_type(args) == FL_VALUE_TYPE_BOOL &&
                         fl_value_get_bool(args);
    begin_drag(self, g_strcmp0(method, "resize") == 0, rtl);
    g_autoptr(FlValue) result = fl_value_new_bool(TRUE);
    response = FL_METHOD_RESPONSE(fl_method_success_response_new(result));
  } else {
    response = FL_METHOD_RESPONSE(fl_method_not_implemented_response_new());
  }
  fl_method_call_respond(call, response, nullptr);
}

static void panel_open(Panel* self, FlValue* args) {
  FlValue* min = read_map(args, "min");
  FlValue* max = read_map(args, "max");
  self->min_width = static_cast<int>(read_number(min, "width", 200));
  self->min_height = static_cast<int>(read_number(min, "height", 56));
  self->max_width = static_cast<int>(read_number(max, "width", 380));
  self->max_height = static_cast<int>(read_number(max, "height", 460));
  if (self->window != nullptr) {
    gtk_widget_show(GTK_WIDGET(self->window));
    return;
  }

  GtkWindow* window = GTK_WINDOW(gtk_window_new(GTK_WINDOW_TOPLEVEL));
  self->window = window;
  gtk_window_set_title(window, "Portfly timer");
  gtk_window_set_decorated(window, FALSE);
  gtk_window_set_keep_above(window, TRUE);
  gtk_window_stick(window);
  gtk_window_set_skip_taskbar_hint(window, TRUE);
  gtk_window_set_skip_pager_hint(window, TRUE);
  gtk_window_set_accept_focus(window, FALSE);
  gtk_window_set_focus_on_map(window, FALSE);
  gtk_window_set_type_hint(window, GDK_WINDOW_TYPE_HINT_UTILITY);
  GdkVisual* visual =
      gdk_screen_get_rgba_visual(gtk_widget_get_screen(GTK_WIDGET(window)));
  if (visual != nullptr) gtk_widget_set_visual(GTK_WIDGET(window), visual);
  gtk_widget_set_app_paintable(GTK_WIDGET(window), TRUE);

  FlValue* size = read_map(args, "size");
  FlValue* bounds = read_map(args, "bounds");
  const int width = static_cast<int>(
      read_number(bounds, "width", read_number(size, "width", 300)));
  const int height = static_cast<int>(
      read_number(bounds, "height", read_number(size, "height", 96)));
  gtk_window_set_default_size(window, width, height);
  GdkGeometry geometry = {};
  geometry.min_width = self->min_width;
  geometry.min_height = self->min_height;
  geometry.max_width = self->max_width;
  geometry.max_height = self->max_height;
  gtk_window_set_geometry_hints(
      window, nullptr, &geometry,
      static_cast<GdkWindowHints>(GDK_HINT_MIN_SIZE | GDK_HINT_MAX_SIZE));

  GdkDisplay* display = gtk_widget_get_display(GTK_WIDGET(window));
  GdkMonitor* monitor = gdk_display_get_primary_monitor(display);
  if (monitor == nullptr) monitor = gdk_display_get_monitor(display, 0);
  GdkRectangle saved = {static_cast<int>(read_number(bounds, "x", -1)),
                        static_cast<int>(read_number(bounds, "y", -1)), width,
                        height};
  gboolean restored = FALSE;
  for (int i = 0; bounds != nullptr && i < gdk_display_get_n_monitors(display);
       i++) {
    GdkRectangle area = {};
    gdk_monitor_get_workarea(gdk_display_get_monitor(display, i), &area);
    restored = restored || gdk_rectangle_intersect(&area, &saved, nullptr);
  }
  if (restored) {
    gtk_window_move(window, saved.x, saved.y);
  } else if (monitor != nullptr) {
    GdkRectangle area = {};
    gdk_monitor_get_workarea(monitor, &area);
    gtk_window_move(window, area.x + area.width - width - kMargin,
                    area.y + kMargin);
  }

  g_autoptr(FlDartProject) project = fl_dart_project_new();
  gchar* arguments[] = {const_cast<gchar*>(kMiniPanelArgument), nullptr};
  fl_dart_project_set_dart_entrypoint_arguments(project, arguments);
  self->view = fl_view_new(project);
  GdkRGBA transparent = {0, 0, 0, 0};
  fl_view_set_background_color(self->view, &transparent);
  gtk_widget_set_size_request(GTK_WIDGET(self->view), self->min_width,
                              self->min_height);
  gtk_widget_show(GTK_WIDGET(self->view));
  gtk_container_add(GTK_CONTAINER(window), GTK_WIDGET(self->view));
  g_signal_connect_swapped(self->view, "first-frame",
                           G_CALLBACK(on_first_frame), self);
  g_signal_connect(window, "configure-event", G_CALLBACK(on_configure), self);
  g_signal_connect(window, "delete-event", G_CALLBACK(on_delete), self);
  gtk_widget_realize(GTK_WIDGET(self->view));
  gdk_property_change(gtk_widget_get_window(GTK_WIDGET(window)),
                      gdk_atom_intern_static_string(
                          "_KDE_NET_WM_BLUR_BEHIND_REGION"),
                      gdk_atom_intern_static_string("CARDINAL"), 32,
                      GDK_PROP_MODE_REPLACE, nullptr, 0);

  g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
  self->channel = fl_method_channel_new(
      fl_engine_get_binary_messenger(fl_view_get_engine(self->view)), kChannel,
      FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(self->channel, panel_method_cb,
                                            self, nullptr);
}

static void panel_line(gpointer data, const gchar* method, FlValue* args) {
  Panel* self = static_cast<Panel*>(data);
  if (g_strcmp0(method, "open") == 0) {
    panel_open(self, args);
  } else if (g_strcmp0(method, "close") == 0) {
    panel_quit(self, FALSE);
  } else if (g_strcmp0(method, "post") == 0 && self->channel != nullptr) {
    fl_method_channel_invoke_method(self->channel, "post", args, nullptr,
                                    nullptr, nullptr);
  }
}

static void panel_hangup(gpointer data) {
  panel_quit(static_cast<Panel*>(data), FALSE);
}

int mini_panel_run(int argc, char** argv) {
  if (fcntl(kPipeFd, F_GETFD) < 0) return 1;
  fcntl(kPipeFd, F_SETFD, FD_CLOEXEC);
  gdk_set_allowed_backends("x11,wayland");
  gtk_init(&argc, &argv);
  Panel* self = g_new0(Panel, 1);
  pipe_open(&self->pipe, kPipeFd, panel_line, panel_hangup, self);
  gtk_main();
  if (self->bounds_timer != 0) g_source_remove(self->bounds_timer);
  g_clear_object(&self->channel);
  if (self->window != nullptr) gtk_widget_destroy(GTK_WIDGET(self->window));
  pipe_close(&self->pipe);
  g_free(self);
  return 0;
}
