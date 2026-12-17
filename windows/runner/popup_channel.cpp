#include "popup_channel.h"

#include <flutter/standard_method_codec.h>
#include <flutter_windows.h>

#include <optional>
#include <utility>

namespace {

using flutter::EncodableMap;
using flutter::EncodableValue;

constexpr double kBaseDpi = 96.0;

double PrimaryScale() {
  const POINT origin = {0, 0};
  HMONITOR monitor = ::MonitorFromPoint(origin, MONITOR_DEFAULTTOPRIMARY);
  return FlutterDesktopGetDpiForMonitor(monitor) / kBaseDpi;
}

const EncodableValue* Lookup(const EncodableMap& map, const char* key) {
  const auto found = map.find(EncodableValue(key));
  return found == map.end() ? nullptr : &found->second;
}

int64_t ReadInt(const EncodableValue* value) {
  if (!value) return 0;
  if (const auto* small = std::get_if<int32_t>(value)) return *small;
  if (const auto* large = std::get_if<int64_t>(value)) return *large;
  return 0;
}

RECT ReadRect(const EncodableValue* value) {
  const auto* box = value ? std::get_if<std::vector<int32_t>>(value) : nullptr;
  if (!box || box->size() != 4) return {};
  return {(*box)[0], (*box)[1], (*box)[2], (*box)[3]};
}

std::optional<PopupContent> ReadContent(const EncodableValue* arguments) {
  const auto* map = arguments ? std::get_if<EncodableMap>(arguments) : nullptr;
  if (!map) return std::nullopt;
  const EncodableValue* pixels = Lookup(*map, "pixels");
  const EncodableValue* payload = Lookup(*map, "payload");
  const auto* bytes =
      pixels ? std::get_if<std::vector<uint8_t>>(pixels) : nullptr;
  const auto* text = payload ? std::get_if<std::string>(payload) : nullptr;
  if (!bytes || !text) return std::nullopt;
  PopupContent content;
  content.id = ReadInt(Lookup(*map, "id"));
  content.width = static_cast<int>(ReadInt(Lookup(*map, "width")));
  content.height = static_cast<int>(ReadInt(Lookup(*map, "height")));
  content.card = ReadRect(Lookup(*map, "card"));
  content.close = ReadRect(Lookup(*map, "close"));
  content.rgba = *bytes;
  content.payload = *text;
  return content;
}

}  // namespace

PopupChannel::PopupChannel(flutter::BinaryMessenger* messenger)
    : channel_(messenger, "portfly/popup",
               &flutter::StandardMethodCodec::GetInstance()),
      popups_([this](const std::string& payload) {
        channel_.InvokeMethod("tap",
                              std::make_unique<EncodableValue>(payload));
      }) {
  channel_.SetMethodCallHandler(
      [this](const auto& call, auto result) { Handle(call, *result); });
}

PopupChannel::~PopupChannel() { channel_.SetMethodCallHandler(nullptr); }

void PopupChannel::Handle(
    const flutter::MethodCall<EncodableValue>& call,
    flutter::MethodResult<EncodableValue>& result) {
  const std::string& method = call.method_name();
  if (method == "scale") {
    result.Success(EncodableValue(PrimaryScale()));
  } else if (method == "show") {
    auto content = ReadContent(call.arguments());
    if (content) popups_.Show(std::move(*content));
    result.Success();
  } else if (method == "cancel") {
    popups_.Cancel(ReadInt(call.arguments()));
    result.Success();
  } else if (method == "cancelAll") {
    popups_.CancelAll();
    result.Success();
  } else {
    result.NotImplemented();
  }
}
