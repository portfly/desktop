import Cocoa
import FlutterMacOS
import ServiceManagement

class MainFlutterWindow: NSWindow {
  private var popups: PopupChannel?
  private var miniPanel: MiniPanel?

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)
    registerAutostart(flutterViewController.engine.binaryMessenger)
    popups = PopupChannel(flutterViewController.engine.binaryMessenger)
    miniPanel = MiniPanel(flutterViewController.engine.binaryMessenger)

    super.awakeFromNib()
  }

  private func registerAutostart(_ messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "portfly/autostart", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      guard #available(macOS 13.0, *) else {
        result(nil)
        return
      }
      let service = SMAppService.mainApp
      switch call.method {
      case "isEnabled":
        result(service.status == .enabled)
      case "setEnabled":
        do {
          if call.arguments as? Bool == true {
            try service.register()
          } else {
            try service.unregister()
          }
        } catch {
          NSLog("Autostart: \(error.localizedDescription)")
        }
        if service.status == .requiresApproval {
          SMAppService.openSystemSettingsLoginItems()
        }
        result(service.status == .enabled)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }
}
