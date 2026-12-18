#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

#include <string.h>

#include "mini_panel.h"
#include "my_application.h"

static void drop_vscode_snap_env() {
  const char* data_dirs = getenv("XDG_DATA_DIRS_VSCODE_SNAP_ORIG");
  if (data_dirs == nullptr) return;
  setenv("XDG_DATA_DIRS", data_dirs, 1);
  const char* names[] = {"GSETTINGS_SCHEMA_DIR", "GTK_PATH", "GTK_EXE_PREFIX", "GTK_IM_MODULE_FILE", "GIO_MODULE_DIR",
                         "GDK_PIXBUF_MODULE_FILE", "GDK_PIXBUF_MODULEDIR", "LOCPATH"};
  for (const char* name : names) unsetenv(name);
}

int main(int argc, char** argv) {
  drop_vscode_snap_env();
  if (argc > 1 && strcmp(argv[1], kMiniPanelArgument) == 0) {
    return mini_panel_run(argc, argv);
  }
  MyApplication* app = my_application_new();
  int status = g_application_run(G_APPLICATION(app), argc, argv);
  g_object_unref(app);
  fflush(nullptr);
  _exit(status);
}
