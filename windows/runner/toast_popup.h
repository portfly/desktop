#ifndef RUNNER_TOAST_POPUP_H_
#define RUNNER_TOAST_POPUP_H_

#include <windows.h>

#include <cstdint>
#include <functional>
#include <memory>
#include <string>
#include <vector>

struct PopupContent {
  int64_t id = 0;
  int width = 0;
  int height = 0;
  RECT card = {};
  RECT close = {};
  std::vector<uint8_t> rgba;
  std::string payload;
};

class PopupStack {
 public:
  using TapHandler = std::function<void(const std::string& payload)>;

  explicit PopupStack(TapHandler on_tap);
  ~PopupStack();

  PopupStack(const PopupStack&) = delete;
  PopupStack& operator=(const PopupStack&) = delete;

  void Show(PopupContent content);
  void Cancel(int64_t id);
  void CancelAll();

 private:
  struct Popup;

  static LRESULT CALLBACK WindowProc(HWND window, UINT message, WPARAM wparam,
                                     LPARAM lparam) noexcept;

  LRESULT Handle(HWND window, UINT message, WPARAM wparam, LPARAM lparam);
  Popup* Find(HWND window);
  void Remove(HWND window);
  void Arrange();
  void Draw(const Popup& popup);
  void Fade(Popup& popup);
  void Age(Popup& popup);
  void Release(HWND window, POINT point);
  bool Hovered() const;

  TapHandler on_tap_;
  std::vector<std::unique_ptr<Popup>> popups_;
};

#endif  // RUNNER_TOAST_POPUP_H_
