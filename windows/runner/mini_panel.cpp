#include "mini_panel.h"

#include <dwmapi.h>
#include <flutter/standard_method_codec.h>
#include <flutter_windows.h>

#include <string>
#include <utility>
#include <vector>

namespace {

using flutter::EncodableList;
using flutter::EncodableMap;
using flutter::EncodableValue;

constexpr wchar_t kClassName[] = L"PORTFLY_MINI_PANEL";
constexpr char kChannel[] = "portfly/mini";
constexpr char kPanelArgument[] = "--mini-panel";
constexpr int kMargin = 24;
constexpr int kCornerRadius = 8;
constexpr double kBaseDpi = 96.0;
constexpr DWORD kRoundCorners = 2;
constexpr DWORD kCornerAttribute = 33;
constexpr int kAccentBlurBehind = 3;
constexpr int kAccentPolicy = 19;

struct AccentPolicy {
  int state;
  int flags;
  DWORD color;
  int animation;
};

struct CompositionData {
  int attribute;
  void* data;
  SIZE_T size;
};

using SetComposition = BOOL(WINAPI*)(HWND, CompositionData*);

void BlurBehind(HWND window) {
  const MARGINS margins = {-1, -1, -1, -1};
  ::DwmExtendFrameIntoClientArea(window, &margins);
  HMODULE user32 = ::GetModuleHandle(L"user32.dll");
  if (!user32) return;
  void* address = reinterpret_cast<void*>(
      ::GetProcAddress(user32, "SetWindowCompositionAttribute"));
  if (!address) return;
  auto set = reinterpret_cast<SetComposition>(address);
  AccentPolicy accent = {kAccentBlurBehind, 0, 0, 0};
  CompositionData data = {kAccentPolicy, &accent, sizeof(accent)};
  set(window, &data);
}

const EncodableValue* Lookup(const EncodableValue* value, const char* key) {
  const auto* map = value ? std::get_if<EncodableMap>(value) : nullptr;
  if (!map) return nullptr;
  const auto found = map->find(EncodableValue(key));
  return found == map->end() ? nullptr : &found->second;
}

double ReadNumber(const EncodableValue* value, double fallback) {
  if (!value) return fallback;
  if (const auto* real = std::get_if<double>(value)) return *real;
  if (const auto* narrow = std::get_if<int32_t>(value)) return *narrow;
  if (const auto* wide = std::get_if<int64_t>(value)) return static_cast<double>(*wide);
  return fallback;
}

SIZE ReadSize(const EncodableValue* value, SIZE fallback) {
  return {static_cast<LONG>(ReadNumber(Lookup(value, "width"), fallback.cx)),
          static_cast<LONG>(ReadNumber(Lookup(value, "height"), fallback.cy))};
}

double ScaleAt(HMONITOR monitor) {
  return FlutterDesktopGetDpiForMonitor(monitor) / kBaseDpi;
}

}

MiniPanel::MiniPanel(flutter::BinaryMessenger* messenger)
    : main_(messenger, kChannel, &flutter::StandardMethodCodec::GetInstance()) {
  WNDCLASS window_class = {};
  window_class.hCursor = ::LoadCursor(nullptr, IDC_ARROW);
  window_class.lpszClassName = kClassName;
  window_class.hInstance = ::GetModuleHandle(nullptr);
  window_class.lpfnWndProc = WindowProc;
  ::RegisterClass(&window_class);
  main_.SetMethodCallHandler(
      [this](const auto& call, auto result) { HandleMain(call, *result); });
}

MiniPanel::~MiniPanel() {
  main_.SetMethodCallHandler(nullptr);
  Close(false);
  ::UnregisterClass(kClassName, ::GetModuleHandle(nullptr));
}

double MiniPanel::Scale() const {
  return window_ ? ::GetDpiForWindow(window_) / kBaseDpi : 1.0;
}

void MiniPanel::HandleMain(const flutter::MethodCall<Value>& call,
                           flutter::MethodResult<Value>& result) {
  const std::string& method = call.method_name();
  if (method == "open") {
    Open(call.arguments());
    result.Success();
  } else if (method == "close") {
    Close(false);
    result.Success();
  } else if (method == "post") {
    if (panel_ && call.arguments()) {
      panel_->InvokeMethod("post", std::make_unique<Value>(*call.arguments()));
    }
    result.Success();
  } else {
    result.NotImplemented();
  }
}

void MiniPanel::HandlePanel(const flutter::MethodCall<Value>& call,
                            flutter::MethodResult<Value>& result) {
  const std::string& method = call.method_name();
  if (method == "post") {
    if (call.arguments()) {
      main_.InvokeMethod("post", std::make_unique<Value>(*call.arguments()));
    }
    result.Success();
  } else if (method == "drag" || method == "resize") {
    result.Success(Value(true));
    const bool rtl = call.arguments() && std::get_if<bool>(call.arguments()) &&
                     std::get<bool>(*call.arguments());
    const WPARAM area =
        method == "drag" ? HTCAPTION : (rtl ? HTBOTTOMLEFT : HTBOTTOMRIGHT);
    const int button =
        ::GetSystemMetrics(SM_SWAPBUTTON) ? VK_RBUTTON : VK_LBUTTON;
    if ((::GetAsyncKeyState(button) & 0x8000) == 0) return;
    ::ReleaseCapture();
    ::SendMessage(window_, WM_NCLBUTTONDOWN, area, 0);
  } else {
    result.NotImplemented();
  }
}

void MiniPanel::Open(const Value* arguments) {
  min_ = ReadSize(Lookup(arguments, "min"), min_);
  max_ = ReadSize(Lookup(arguments, "max"), max_);
  if (window_) {
    ::ShowWindow(window_, SW_SHOWNOACTIVATE);
    return;
  }

  const Value* saved = Lookup(arguments, "bounds");
  const SIZE size = ReadSize(Lookup(arguments, "size"), min_);
  RECT bounds = {};
  bool restored = false;
  if (saved) {
    bounds.left = static_cast<LONG>(ReadNumber(Lookup(saved, "x"), 0));
    bounds.top = static_cast<LONG>(ReadNumber(Lookup(saved, "y"), 0));
    bounds.right = bounds.left +
                   static_cast<LONG>(ReadNumber(Lookup(saved, "width"), 0));
    bounds.bottom = bounds.top +
                    static_cast<LONG>(ReadNumber(Lookup(saved, "height"), 0));
    restored = bounds.right > bounds.left && bounds.bottom > bounds.top &&
               ::MonitorFromRect(&bounds, MONITOR_DEFAULTTONULL) != nullptr;
  }
  if (!restored) {
    const POINT origin = {0, 0};
    HMONITOR monitor = ::MonitorFromPoint(origin, MONITOR_DEFAULTTOPRIMARY);
    MONITORINFO info = {};
    info.cbSize = sizeof(info);
    ::GetMonitorInfo(monitor, &info);
    const double scale = ScaleAt(monitor);
    const LONG width = static_cast<LONG>(size.cx * scale);
    const LONG height = static_cast<LONG>(size.cy * scale);
    const LONG margin = static_cast<LONG>(kMargin * scale);
    bounds.right = info.rcWork.right - margin;
    bounds.left = bounds.right - width;
    bounds.top = info.rcWork.top + margin;
    bounds.bottom = bounds.top + height;
  }

  window_ = ::CreateWindowEx(
      WS_EX_TOOLWINDOW | WS_EX_TOPMOST | WS_EX_NOACTIVATE,
      kClassName, L"Portfly timer", WS_POPUP | WS_CLIPCHILDREN, bounds.left,
      bounds.top, bounds.right - bounds.left, bounds.bottom - bounds.top,
      nullptr, nullptr, ::GetModuleHandle(nullptr), this);
  if (!window_) return;
  BlurBehind(window_);
  const DWORD corners = kRoundCorners;
  region_ = FAILED(::DwmSetWindowAttribute(window_, kCornerAttribute, &corners,
                                           sizeof(corners)));
  Round();

  flutter::DartProject project(L"data");
  project.set_dart_entrypoint_arguments({kPanelArgument});
  controller_ = std::make_unique<flutter::FlutterViewController>(
      bounds.right - bounds.left, bounds.bottom - bounds.top, project);
  if (!controller_->engine() || !controller_->view()) {
    Close(true);
    return;
  }
  panel_ = std::make_unique<Channel>(
      controller_->engine()->messenger(), kChannel,
      &flutter::StandardMethodCodec::GetInstance());
  panel_->SetMethodCallHandler(
      [this](const auto& call, auto result) { HandlePanel(call, *result); });
  HWND view = controller_->view()->GetNativeWindow();
  ::SetParent(view, window_);
  ::MoveWindow(view, 0, 0, bounds.right - bounds.left,
               bounds.bottom - bounds.top, TRUE);
  ::ShowWindow(window_, SW_SHOWNOACTIVATE);
}

void MiniPanel::Round() {
  RECT client = {};
  if (!region_ || !::GetClientRect(window_, &client)) return;
  const int radius = static_cast<int>(kCornerRadius * 2 * Scale());
  ::SetWindowRgn(window_,
                 ::CreateRoundRectRgn(0, 0, client.right + 1, client.bottom + 1,
                                      radius, radius),
                 TRUE);
}

void MiniPanel::Close(bool notify) {
  if (panel_) panel_->SetMethodCallHandler(nullptr);
  panel_ = nullptr;
  controller_ = nullptr;
  if (window_) {
    HWND window = std::exchange(window_, nullptr);
    ::SetWindowLongPtr(window, GWLP_USERDATA, 0);
    ::DestroyWindow(window);
  }
  if (notify) main_.InvokeMethod("closed", nullptr);
}

void MiniPanel::ReportBounds() {
  RECT rect = {};
  if (!window_ || !::GetWindowRect(window_, &rect)) return;
  main_.InvokeMethod(
      "bounds", std::make_unique<Value>(EncodableMap{
                    {Value("x"), Value(static_cast<int32_t>(rect.left))},
                    {Value("y"), Value(static_cast<int32_t>(rect.top))},
                    {Value("width"),
                     Value(static_cast<int32_t>(rect.right - rect.left))},
                    {Value("height"),
                     Value(static_cast<int32_t>(rect.bottom - rect.top))},
                }));
}

LRESULT MiniPanel::Handle(UINT message, WPARAM wparam, LPARAM lparam) {
  if (controller_) {
    auto handled =
        controller_->HandleTopLevelWindowProc(window_, message, wparam, lparam);
    if (handled) return *handled;
  }
  switch (message) {
    case WM_MOUSEACTIVATE:
      return MA_NOACTIVATE;
    case WM_SIZE:
      if (controller_) {
        RECT client = {};
        ::GetClientRect(window_, &client);
        ::MoveWindow(controller_->view()->GetNativeWindow(), 0, 0,
                     client.right, client.bottom, TRUE);
      }
      Round();
      return 0;
    case WM_GETMINMAXINFO: {
      auto* info = reinterpret_cast<MINMAXINFO*>(lparam);
      const double scale = Scale();
      info->ptMinTrackSize = {static_cast<LONG>(min_.cx * scale),
                              static_cast<LONG>(min_.cy * scale)};
      info->ptMaxTrackSize = {static_cast<LONG>(max_.cx * scale),
                              static_cast<LONG>(max_.cy * scale)};
      return 0;
    }
    case WM_DPICHANGED: {
      const auto* suggested = reinterpret_cast<RECT*>(lparam);
      ::SetWindowPos(window_, nullptr, suggested->left, suggested->top,
                     suggested->right - suggested->left,
                     suggested->bottom - suggested->top,
                     SWP_NOZORDER | SWP_NOACTIVATE);
      return 0;
    }
    case WM_EXITSIZEMOVE:
      ReportBounds();
      return 0;
    case WM_CLOSE:
      Close(true);
      return 0;
  }
  return ::DefWindowProc(window_, message, wparam, lparam);
}

LRESULT CALLBACK MiniPanel::WindowProc(HWND window, UINT message,
                                       WPARAM wparam, LPARAM lparam) noexcept {
  if (message == WM_NCCREATE) {
    auto* create = reinterpret_cast<CREATESTRUCT*>(lparam);
    auto* panel = static_cast<MiniPanel*>(create->lpCreateParams);
    ::SetWindowLongPtr(window, GWLP_USERDATA, reinterpret_cast<LONG_PTR>(panel));
    panel->window_ = window;
  }
  auto* panel =
      reinterpret_cast<MiniPanel*>(::GetWindowLongPtr(window, GWLP_USERDATA));
  if (!panel || panel->window_ != window) {
    return ::DefWindowProc(window, message, wparam, lparam);
  }
  return panel->Handle(message, wparam, lparam);
}
