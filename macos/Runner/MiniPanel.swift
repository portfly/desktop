import Cocoa
import FlutterMacOS

private let margin: CGFloat = 24
private let panelArgument = "--mini-panel"
private let cornerRadius: CGFloat = 16

private func glass(_ size: NSSize) -> NSVisualEffectView {
  let view = NSVisualEffectView(frame: NSRect(origin: .zero, size: size))
  view.material = .popover
  view.blendingMode = .behindWindow
  view.state = .active
  view.autoresizingMask = [.width, .height]
  let side = cornerRadius * 2 + 1
  let mask = NSImage(size: NSSize(width: side, height: side), flipped: false) { rect in
    NSColor.black.setFill()
    NSBezierPath(roundedRect: rect, xRadius: cornerRadius, yRadius: cornerRadius).fill()
    return true
  }
  mask.capInsets = NSEdgeInsets(top: cornerRadius, left: cornerRadius, bottom: cornerRadius, right: cornerRadius)
  mask.resizingMode = .stretch
  view.maskImage = mask
  return view
}

private final class MiniWindow: NSPanel {
  override var canBecomeKey: Bool { false }
  override var canBecomeMain: Bool { false }
}

final class MiniPanel: NSObject, NSWindowDelegate {
  private let main: FlutterMethodChannel
  private var panelChannel: FlutterMethodChannel?
  private var window: MiniWindow?
  private var engine: FlutterEngine?
  private var controller: FlutterViewController?
  private var minSize = NSSize(width: 200, height: 56)
  private var maxSize = NSSize(width: 380, height: 460)
  private var resizeOrigin: NSRect?

  init(_ messenger: FlutterBinaryMessenger) {
    main = FlutterMethodChannel(name: "portfly/mini", binaryMessenger: messenger)
    super.init()
    main.setMethodCallHandler { [weak self] call, result in
      self?.handleMain(call, result)
    }
  }

  private func handleMain(_ call: FlutterMethodCall, _ result: FlutterResult) {
    switch call.method {
    case "open":
      open(call.arguments as? [String: Any] ?? [:])
      result(nil)
    case "close":
      close(notify: false)
      result(nil)
    case "post":
      panelChannel?.invokeMethod("post", arguments: call.arguments)
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func handlePanel(_ call: FlutterMethodCall, _ result: FlutterResult) {
    switch call.method {
    case "post":
      main.invokeMethod("post", arguments: call.arguments)
      result(nil)
    case "drag":
      result(true)
      if let window = window, let event = window.currentEvent ?? NSApp.currentEvent {
        window.performDrag(with: event)
      }
    case "resizeBy":
      resize(by: call.arguments as? [String: Any] ?? [:])
      result(nil)
    case "resizeEnd":
      resizeOrigin = nil
      reportBounds()
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func size(_ value: Any?, _ fallback: NSSize) -> NSSize {
    guard let map = value as? [String: Any] else { return fallback }
    return NSSize(
      width: (map["width"] as? NSNumber).map { CGFloat($0.doubleValue) } ?? fallback.width,
      height: (map["height"] as? NSNumber).map { CGFloat($0.doubleValue) } ?? fallback.height)
  }

  private func open(_ arguments: [String: Any]) {
    minSize = size(arguments["min"], minSize)
    maxSize = size(arguments["max"], maxSize)
    if let window = window {
      window.orderFrontRegardless()
      return
    }

    var frame = NSRect(origin: .zero, size: size(arguments["size"], minSize))
    if let saved = arguments["bounds"] as? [String: Any],
      let x = (saved["x"] as? NSNumber)?.doubleValue, let y = (saved["y"] as? NSNumber)?.doubleValue
    {
      let candidate = NSRect(origin: NSPoint(x: x, y: y), size: size(saved, frame.size))
      if NSScreen.screens.contains(where: { $0.visibleFrame.intersects(candidate) }) { frame = candidate }
    }
    if frame.origin == .zero, let area = NSScreen.screens.first?.visibleFrame {
      frame.origin = NSPoint(x: area.maxX - frame.width - margin, y: area.maxY - frame.height - margin)
    }

    let project = FlutterDartProject()
    project.dartEntrypointArguments = [panelArgument]
    let engine = FlutterEngine(name: "mini-panel", project: project)
    engine.run(withEntrypoint: nil)
    let controller = FlutterViewController(engine: engine, nibName: nil, bundle: nil)
    controller.backgroundColor = .clear
    controller.mouseTrackingMode = FlutterMouseTrackingMode(rawValue: 3) ?? controller.mouseTrackingMode

    let window = MiniWindow(
      contentRect: frame, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
    let effect = glass(frame.size)
    controller.view.frame = effect.bounds
    controller.view.autoresizingMask = [.width, .height]
    effect.addSubview(controller.view)
    window.contentView = effect
    window.setFrame(frame, display: false)
    window.isReleasedWhenClosed = false
    window.isOpaque = false
    window.backgroundColor = .clear
    window.hasShadow = true
    window.level = .floating
    window.hidesOnDeactivate = false
    window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
    window.minSize = minSize
    window.maxSize = maxSize
    window.delegate = self

    let channel = FlutterMethodChannel(name: "portfly/mini", binaryMessenger: engine.binaryMessenger)
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handlePanel(call, result)
    }
    self.engine = engine
    self.controller = controller
    self.window = window
    panelChannel = channel
    window.orderFrontRegardless()
  }

  private func resize(by delta: [String: Any]) {
    guard let window = window else { return }
    let start = resizeOrigin ?? window.frame
    resizeOrigin = start
    let dx = CGFloat((delta["dx"] as? NSNumber)?.doubleValue ?? 0)
    let dy = CGFloat((delta["dy"] as? NSNumber)?.doubleValue ?? 0)
    let rtl = delta["rtl"] as? Bool ?? false
    let width = min(max(start.width + (rtl ? -dx : dx), minSize.width), maxSize.width)
    let height = min(max(start.height + dy, minSize.height), maxSize.height)
    let x = rtl ? start.maxX - width : start.minX
    window.setFrame(NSRect(x: x, y: start.maxY - height, width: width, height: height), display: true)
  }

  private func reportBounds() {
    guard let frame = window?.frame else { return }
    main.invokeMethod(
      "bounds",
      arguments: ["x": frame.minX, "y": frame.minY, "width": frame.width, "height": frame.height])
  }

  func windowDidMove(_ notification: Notification) {
    reportBounds()
  }

  func windowWillClose(_ notification: Notification) {
    close(notify: true)
  }

  private func close(notify: Bool) {
    panelChannel?.setMethodCallHandler(nil)
    panelChannel = nil
    if let window = window {
      self.window = nil
      window.delegate = nil
      window.orderOut(nil)
      window.contentView = nil
    }
    controller = nil
    engine?.shutDownEngine()
    engine = nil
    if notify { main.invokeMethod("closed", arguments: nil) }
  }
}
