#include "mini_panel.h"

#include <gtk/gtk.h>

namespace {

constexpr char kChannel[] = "portfly/mini";
constexpr char kPanelArgument[] = "--mini-panel";
constexpr int kMargin = 24;
constexpr guint kBoundsDelayMs = 400;

}

struct _MiniPanel {
  FlMethodChannel* main;
  FlMethodChannel* panel;
  GtkWindow* window;
  FlView* view;
  guint bounds_timer;
  int min_width;
  int min_height;
  int max_width;
  int max_height;
};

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

static void mini_panel_close(MiniPanel* self, gboolean notify);

static gboolean report_bounds(gpointer data) {
  MiniPanel* self = static_cast<MiniPanel*>(data);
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
  fl_method_channel_invoke_method(self->main, "bounds", bounds, nullptr,
                                  nullptr, nullptr);
  return G_SOURCE_REMOVE;
}

static gboolean on_configure(GtkWidget* widget, GdkEvent* event,
                             gpointer data) {
  MiniPanel* self = static_cast<MiniPanel*>(data);
  if (self->bounds_timer != 0) g_source_remove(self->bounds_timer);
  self->bounds_timer = g_timeout_add(kBoundsDelayMs, report_bounds, self);
  return FALSE;
}

static gboolean on_delete(GtkWidget* widget, GdkEvent* event, gpointer data) {
  mini_panel_close(static_cast<MiniPanel*>(data), TRUE);
  return TRUE;
}

static void on_first_frame(gpointer data, FlView* view) {
  MiniPanel* self = static_cast<MiniPanel*>(data);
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

static void begin_drag(MiniPanel* self, gboolean resize, gboolean rtl) {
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
  MiniPanel* self = static_cast<MiniPanel*>(data);
  const gchar* method = fl_method_call_get_name(call);
  FlValue* args = fl_method_call_get_args(call);
  g_autoptr(FlMethodResponse) response = nullptr;
  if (g_strcmp0(method, "post") == 0) {
    fl_method_channel_invoke_method(self->main, "post", args, nullptr, nullptr,
                                    nullptr);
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

static void mini_panel_open(MiniPanel* self, FlValue* args) {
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
  if (bounds != nullptr) {
    gtk_window_move(window, static_cast<int>(read_number(bounds, "x", 0)),
                    static_cast<int>(read_number(bounds, "y", 0)));
  } else if (monitor != nullptr) {
    GdkRectangle area = {};
    gdk_monitor_get_workarea(monitor, &area);
    gtk_window_move(window, area.x + area.width - width - kMargin,
                    area.y + kMargin);
  }

  g_autoptr(FlDartProject) project = fl_dart_project_new();
  gchar* arguments[] = {const_cast<gchar*>(kPanelArgument), nullptr};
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

  g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
  self->panel = fl_method_channel_new(
      fl_engine_get_binary_messenger(fl_view_get_engine(self->view)), kChannel,
      FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(self->panel, panel_method_cb, self,
                                            nullptr);
}

static void mini_panel_close(MiniPanel* self, gboolean notify) {
  if (self->bounds_timer != 0) {
    g_source_remove(self->bounds_timer);
    self->bounds_timer = 0;
  }
  g_clear_object(&self->panel);
  self->view = nullptr;
  if (self->window != nullptr) {
    GtkWidget* window = GTK_WIDGET(self->window);
    self->window = nullptr;
    gtk_widget_destroy(window);
  }
  if (notify) {
    fl_method_channel_invoke_method(self->main, "closed", nullptr, nullptr,
                                    nullptr, nullptr);
  }
}

static void main_method_cb(FlMethodChannel* channel, FlMethodCall* call,
                           gpointer data) {
  MiniPanel* self = static_cast<MiniPanel*>(data);
  const gchar* method = fl_method_call_get_name(call);
  FlValue* args = fl_method_call_get_args(call);
  g_autoptr(FlMethodResponse) response =
      FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
  if (g_strcmp0(method, "open") == 0) {
    mini_panel_open(self, args);
  } else if (g_strcmp0(method, "close") == 0) {
    mini_panel_close(self, FALSE);
  } else if (g_strcmp0(method, "post") == 0) {
    if (self->panel != nullptr) {
      fl_method_channel_invoke_method(self->panel, "post", args, nullptr,
                                      nullptr, nullptr);
    }
  } else {
    g_clear_object(&response);
    response = FL_METHOD_RESPONSE(fl_method_not_implemented_response_new());
  }
  fl_method_call_respond(call, response, nullptr);
}

MiniPanel* mini_panel_new(FlBinaryMessenger* messenger) {
  MiniPanel* self = g_new0(MiniPanel, 1);
  g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
  self->main = fl_method_channel_new(messenger, kChannel, FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(self->main, main_method_cb, self,
                                            nullptr);
  return self;
}

void mini_panel_free(MiniPanel* self) {
  if (self == nullptr) return;
  mini_panel_close(self, FALSE);
  fl_method_channel_set_method_call_handler(self->main, nullptr, nullptr,
                                            nullptr);
  g_clear_object(&self->main);
  g_free(self);
}
