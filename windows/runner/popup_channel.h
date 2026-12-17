#ifndef RUNNER_POPUP_CHANNEL_H_
#define RUNNER_POPUP_CHANNEL_H_

#include <flutter/binary_messenger.h>
#include <flutter/encodable_value.h>
#include <flutter/method_channel.h>

#include <memory>

#include "toast_popup.h"

class PopupChannel {
 public:
  explicit PopupChannel(flutter::BinaryMessenger* messenger);
  ~PopupChannel();

  PopupChannel(const PopupChannel&) = delete;
  PopupChannel& operator=(const PopupChannel&) = delete;

 private:
  void Handle(const flutter::MethodCall<flutter::EncodableValue>& call,
              flutter::MethodResult<flutter::EncodableValue>& result);

  flutter::MethodChannel<flutter::EncodableValue> channel_;
  PopupStack popups_;
};

#endif  // RUNNER_POPUP_CHANNEL_H_
