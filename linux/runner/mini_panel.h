#ifndef RUNNER_MINI_PANEL_H_
#define RUNNER_MINI_PANEL_H_

#include <flutter_linux/flutter_linux.h>

typedef struct _MiniPanel MiniPanel;

extern const char kMiniPanelArgument[];

MiniPanel* mini_panel_new(FlBinaryMessenger* messenger);

void mini_panel_free(MiniPanel* self);

int mini_panel_run(int argc, char** argv);

#endif
