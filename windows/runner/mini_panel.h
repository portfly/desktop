#ifndef RUNNER_MINI_PANEL_H_
#define RUNNER_MINI_PANEL_H_

#include <flutter/binary_messenger.h>
#include <flutter/encodable_value.h>
#include <flutter/flutter_view_controller.h>
#include <flutter/method_channel.h>
#include <windows.h>

#include <memory>

class MiniPanel {
 public:
  explicit MiniPanel(flutter::BinaryMessenger* messenger);
  ~MiniPanel();

  MiniPanel(const MiniPanel&) = delete;
  MiniPanel& operator=(const MiniPanel&) = delete;

 private:
  using Value = flutter::EncodableValue;
  using Channel = flutter::MethodChannel<Value>;

  static LRESULT CALLBACK WindowProc(HWND window, UINT message, WPARAM wparam,
                                     LPARAM lparam) noexcept;

  void HandleMain(const flutter::MethodCall<Value>& call,
                  flutter::MethodResult<Value>& result);
  void HandlePanel(const flutter::MethodCall<Value>& call,
                   flutter::MethodResult<Value>& result);
  LRESULT Handle(UINT message, WPARAM wparam, LPARAM lparam);
  void Open(const Value* arguments);
  void Close(bool notify);
  void ReportBounds();
  double Scale() const;
  void Round();

  Channel main_;
  std::unique_ptr<flutter::FlutterViewController> controller_;
  std::unique_ptr<Channel> panel_;
  HWND window_ = nullptr;
  bool region_ = false;
  SIZE min_ = {200, 56};
  SIZE max_ = {380, 460};
};

#endif
