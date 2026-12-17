#include "toast_popup.h"

#include <mmsystem.h>
#include <shellapi.h>

#include <algorithm>
#include <utility>

namespace {

constexpr wchar_t kClassName[] = L"PORTFLY_TOAST_POPUP";
constexpr size_t kMaxPopups = 3;
constexpr int kLifeMs = 7000;
constexpr int kAwayMs = 60000;
constexpr UINT_PTR kLifeTimer = 1;
constexpr UINT_PTR kFadeTimer = 2;
constexpr int kLifeTickMs = 100;
constexpr int kFadeTickMs = 15;
constexpr int kFadeStep = 26;
constexpr int kOpaque = 255;

bool PopupsAllowed() {
  QUERY_USER_NOTIFICATION_STATE state;
  if (FAILED(::SHQueryUserNotificationState(&state))) return true;
  return state != QUNS_RUNNING_D3D_FULL_SCREEN &&
         state != QUNS_PRESENTATION_MODE;
}

bool UserAway() {
  LASTINPUTINFO input = {};
  input.cbSize = sizeof(input);
  if (!::GetLastInputInfo(&input)) return false;
  return ::GetTickCount() - input.dwTime > static_cast<DWORD>(kAwayMs);
}

HBITMAP CreateBitmap(const PopupContent& content) {
  BITMAPINFO info = {};
  info.bmiHeader.biSize = sizeof(info.bmiHeader);
  info.bmiHeader.biWidth = content.width;
  info.bmiHeader.biHeight = -content.height;
  info.bmiHeader.biPlanes = 1;
  info.bmiHeader.biBitCount = 32;
  info.bmiHeader.biCompression = BI_RGB;
  void* bits = nullptr;
  HBITMAP bitmap =
      ::CreateDIBSection(nullptr, &info, DIB_RGB_COLORS, &bits, nullptr, 0);
  if (!bitmap) return nullptr;
  auto* target = static_cast<uint8_t*>(bits);
  for (size_t i = 0; i + 3 < content.rgba.size(); i += 4) {
    target[i] = content.rgba[i + 2];
    target[i + 1] = content.rgba[i + 1];
    target[i + 2] = content.rgba[i];
    target[i + 3] = content.rgba[i + 3];
  }
  return bitmap;
}

}  // namespace

struct PopupStack::Popup {
  ~Popup() {
    if (window) {
      ::SetWindowLongPtr(window, GWLP_USERDATA, 0);
      ::DestroyWindow(window);
    }
    if (bitmap) ::DeleteObject(bitmap);
  }

  HWND window = nullptr;
  HBITMAP bitmap = nullptr;
  PopupContent content;
  int life = kLifeMs;
  int alpha = 0;
  int fade = kFadeStep;
  bool pressed = false;
};

PopupStack::PopupStack(TapHandler on_tap) : on_tap_(std::move(on_tap)) {
  WNDCLASS window_class = {};
  window_class.hCursor = ::LoadCursor(nullptr, IDC_HAND);
  window_class.lpszClassName = kClassName;
  window_class.hInstance = ::GetModuleHandle(nullptr);
  window_class.lpfnWndProc = WindowProc;
  ::RegisterClass(&window_class);
}

PopupStack::~PopupStack() {
  popups_.clear();
  ::UnregisterClass(kClassName, ::GetModuleHandle(nullptr));
}

void PopupStack::Show(PopupContent content) {
  if (content.width <= 0 || content.height <= 0 ||
      content.rgba.size() != static_cast<size_t>(content.width) *
                                 static_cast<size_t>(content.height) * 4) {
    return;
  }
  if (!PopupsAllowed()) return;
  HBITMAP bitmap = CreateBitmap(content);
  if (!bitmap) return;
  content.rgba = {};

  auto existing = std::find_if(
      popups_.begin(), popups_.end(),
      [&](const auto& popup) { return popup->content.id == content.id; });
  if (existing != popups_.end()) {
    Popup& popup = **existing;
    ::DeleteObject(popup.bitmap);
    popup.bitmap = bitmap;
    popup.content = std::move(content);
    popup.life = kLifeMs;
    popup.fade = kFadeStep;
    popup.pressed = false;
    ::SetTimer(popup.window, kFadeTimer, kFadeTickMs, nullptr);
  } else {
    auto popup = std::make_unique<Popup>();
    popup->bitmap = bitmap;
    popup->content = std::move(content);
    popup->window = ::CreateWindowEx(
        WS_EX_LAYERED | WS_EX_TOPMOST | WS_EX_TOOLWINDOW | WS_EX_NOACTIVATE,
        kClassName, L"Portfly", WS_POPUP, 0, 0, popup->content.width,
        popup->content.height, nullptr, nullptr, ::GetModuleHandle(nullptr),
        nullptr);
    if (!popup->window) return;
    ::SetWindowLongPtr(popup->window, GWLP_USERDATA,
                       reinterpret_cast<LONG_PTR>(this));
    ::SetTimer(popup->window, kLifeTimer, kLifeTickMs, nullptr);
    ::SetTimer(popup->window, kFadeTimer, kFadeTickMs, nullptr);
    popups_.push_back(std::move(popup));
    if (popups_.size() > kMaxPopups) popups_.erase(popups_.begin());
  }
  Arrange();
  ::PlaySound(L"Notification.Default", nullptr,
              SND_ALIAS | SND_ASYNC | SND_NODEFAULT);
}

void PopupStack::Cancel(int64_t id) {
  popups_.erase(std::remove_if(popups_.begin(), popups_.end(),
                               [id](const auto& popup) {
                                 return popup->content.id == id;
                               }),
                popups_.end());
  Arrange();
}

void PopupStack::CancelAll() { popups_.clear(); }

PopupStack::Popup* PopupStack::Find(HWND window) {
  for (const auto& popup : popups_) {
    if (popup->window == window) return popup.get();
  }
  return nullptr;
}

void PopupStack::Remove(HWND window) {
  popups_.erase(std::remove_if(popups_.begin(), popups_.end(),
                               [window](const auto& popup) {
                                 return popup->window == window;
                               }),
                popups_.end());
  Arrange();
}

void PopupStack::Arrange() {
  RECT area = {};
  ::SystemParametersInfo(SPI_GETWORKAREA, 0, &area, 0);
  int bottom = area.bottom;
  for (const auto& popup : popups_) {
    const PopupContent& content = popup->content;
    ::SetWindowPos(popup->window, HWND_TOPMOST, area.right - content.width,
                   bottom - content.height, content.width, content.height,
                   SWP_NOACTIVATE);
    Draw(*popup);
    ::ShowWindow(popup->window, SW_SHOWNOACTIVATE);
    bottom -= content.card.bottom;
  }
}

void PopupStack::Draw(const Popup& popup) {
  HDC screen = ::GetDC(nullptr);
  HDC memory = ::CreateCompatibleDC(screen);
  HGDIOBJ previous = ::SelectObject(memory, popup.bitmap);
  SIZE size = {popup.content.width, popup.content.height};
  POINT origin = {0, 0};
  BLENDFUNCTION blend = {AC_SRC_OVER, 0, static_cast<BYTE>(popup.alpha),
                         AC_SRC_ALPHA};
  ::UpdateLayeredWindow(popup.window, screen, nullptr, &size, memory, &origin,
                        0, &blend, ULW_ALPHA);
  ::SelectObject(memory, previous);
  ::DeleteDC(memory);
  ::ReleaseDC(nullptr, screen);
}

void PopupStack::Fade(Popup& popup) {
  popup.alpha = std::clamp(popup.alpha + popup.fade, 0, kOpaque);
  if (popup.alpha == 0) {
    Remove(popup.window);
    return;
  }
  if (popup.alpha == kOpaque) ::KillTimer(popup.window, kFadeTimer);
  Draw(popup);
}

void PopupStack::Age(Popup& popup) {
  if (Hovered()) {
    if (popup.fade < 0) {
      popup.fade = kFadeStep;
      popup.life = kLifeMs;
    }
    return;
  }
  if (popup.life <= 0 || UserAway()) return;
  popup.life -= kLifeTickMs;
  if (popup.life > 0) return;
  popup.fade = -kFadeStep;
  ::SetTimer(popup.window, kFadeTimer, kFadeTickMs, nullptr);
}

bool PopupStack::Hovered() const {
  POINT cursor = {};
  if (!::GetCursorPos(&cursor)) return false;
  HWND window = ::WindowFromPoint(cursor);
  return std::any_of(popups_.begin(), popups_.end(), [&](const auto& popup) {
    if (popup->window != window) return false;
    POINT point = cursor;
    ::ScreenToClient(window, &point);
    return ::PtInRect(&popup->content.card, point) != FALSE;
  });
}

void PopupStack::Release(HWND window, POINT point) {
  Popup* popup = Find(window);
  if (!popup || !popup->pressed) return;
  popup->pressed = false;
  if (!::PtInRect(&popup->content.card, point)) return;
  const bool closed = ::PtInRect(&popup->content.close, point) != FALSE;
  const std::string payload = popup->content.payload;
  Remove(window);
  if (!closed) on_tap_(payload);
}

LRESULT PopupStack::Handle(HWND window, UINT message, WPARAM wparam,
                           LPARAM lparam) {
  const POINT point = {static_cast<short>(LOWORD(lparam)),
                       static_cast<short>(HIWORD(lparam))};
  switch (message) {
    case WM_TIMER:
      if (Popup* popup = Find(window)) {
        if (wparam == kFadeTimer) {
          Fade(*popup);
        } else {
          Age(*popup);
        }
      }
      return 0;
    case WM_MOUSEACTIVATE:
      return MA_NOACTIVATE;
    case WM_LBUTTONDOWN:
      if (Popup* popup = Find(window)) popup->pressed = true;
      return 0;
    case WM_LBUTTONUP:
      Release(window, point);
      return 0;
    case WM_DISPLAYCHANGE:
    case WM_SETTINGCHANGE:
      Arrange();
      return 0;
  }
  return ::DefWindowProc(window, message, wparam, lparam);
}

LRESULT CALLBACK PopupStack::WindowProc(HWND window, UINT message,
                                        WPARAM wparam,
                                        LPARAM lparam) noexcept {
  auto* stack = reinterpret_cast<PopupStack*>(
      ::GetWindowLongPtr(window, GWLP_USERDATA));
  if (!stack) return ::DefWindowProc(window, message, wparam, lparam);
  return stack->Handle(window, message, wparam, lparam);
}
