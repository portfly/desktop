import Cocoa
import FlutterMacOS

private let maxPopups = 3
private let life: TimeInterval = 7
private let awayLimit: TimeInterval = 60
private let tick: TimeInterval = 0.1
private let fadeTime: TimeInterval = 0.15

struct PopupContent {
  let id: Int
  let image: NSImage
  let card: NSRect
  let close: NSRect
  let payload: String

  init?(_ arguments: Any?, scale: CGFloat) {
    guard
      let map = arguments as? [String: Any],
      let id = map["id"] as? Int,
      let width = map["width"] as? Int,
      let height = map["height"] as? Int,
      let card = PopupContent.rect(map["card"], scale: scale),
      let close = PopupContent.rect(map["close"], scale: scale),
      let pixels = (map["pixels"] as? FlutterStandardTypedData)?.data,
      let payload = map["payload"] as? String,
      width > 0, height > 0, pixels.count == width * height * 4,
      let provider = CGDataProvider(data: pixels as CFData),
      let picture = CGImage(
        width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: width * 4,
        space: CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB(),
        bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
        provider: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent)
    else { return nil }
    self.id = id
    self.image = NSImage(cgImage: picture, size: NSSize(width: CGFloat(width) / scale, height: CGFloat(height) / scale))
    self.card = card
    self.close = close
    self.payload = payload
  }

  private static func rect(_ value: Any?, scale: CGFloat) -> NSRect? {
    guard let data = (value as? FlutterStandardTypedData)?.data, data.count == 16 else { return nil }
    let box = data.withUnsafeBytes { raw in
      (0..<4).map { CGFloat(raw.loadUnaligned(fromByteOffset: $0 * 4, as: Int32.self)) / scale }
    }
    return NSRect(x: box[0], y: box[1], width: box[2] - box[0], height: box[3] - box[1])
  }
}

private final class PopupView: NSView {
  var content: PopupContent {
    didSet { needsDisplay = true }
  }
  var onClick: ((_ closed: Bool) -> Void)?

  init(_ content: PopupContent) {
    self.content = content
    super.init(frame: NSRect(origin: .zero, size: content.image.size))
  }

  required init?(coder: NSCoder) { nil }

  override var isFlipped: Bool { true }

  override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

  override func draw(_ dirtyRect: NSRect) {
    content.image.draw(in: bounds, from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil)
  }

  override func resetCursorRects() {
    addCursorRect(content.card, cursor: .pointingHand)
  }

  override func mouseDown(with event: NSEvent) {}

  override func mouseUp(with event: NSEvent) {
    let point = convert(event.locationInWindow, from: nil)
    guard content.card.contains(point) else { return }
    onClick?(content.close.contains(point))
  }
}

private final class Popup {
  let panel: NSPanel
  let view: PopupView
  var left = life
  var fading = false

  init(_ content: PopupContent) {
    view = PopupView(content)
    panel = NSPanel(
      contentRect: view.frame, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
    panel.isReleasedWhenClosed = false
    panel.isOpaque = false
    panel.backgroundColor = .clear
    panel.hasShadow = false
    panel.hidesOnDeactivate = false
    panel.canHide = false
    panel.level = .statusBar
    panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
    panel.contentView = view
    panel.alphaValue = 0
  }

  var hovered: Bool {
    let point = view.convert(panel.mouseLocationOutsideOfEventStream, from: nil)
    return view.content.card.contains(point)
  }

  func fade(to alpha: CGFloat, then done: (() -> Void)? = nil) {
    NSAnimationContext.runAnimationGroup(
      { context in
        context.duration = fadeTime
        panel.animator().alphaValue = alpha
      }, completionHandler: done)
  }
}

final class PopupChannel {
  private let channel: FlutterMethodChannel
  private var popups: [Popup] = []
  private var timer: Timer?

  init(_ messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "portfly/popup", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call, result)
    }
    NotificationCenter.default.addObserver(
      self, selector: #selector(arrange), name: NSApplication.didChangeScreenParametersNotification, object: nil)
  }

  private var scale: CGFloat { NSScreen.screens.first?.backingScaleFactor ?? 1 }

  private func handle(_ call: FlutterMethodCall, _ result: FlutterResult) {
    switch call.method {
    case "scale":
      result(Double(scale))
    case "show":
      if let content = PopupContent(call.arguments, scale: scale) { show(content) }
      result(nil)
    case "cancel":
      if let id = call.arguments as? Int { remove { $0.view.content.id == id } }
      result(nil)
    case "cancelAll":
      remove { _ in true }
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func show(_ content: PopupContent) {
    if let popup = popups.first(where: { $0.view.content.id == content.id }) {
      popup.view.content = content
      popup.left = life
      popup.fading = false
      popup.fade(to: 1)
    } else {
      let popup = Popup(content)
      popup.view.onClick = { [weak self, weak popup] closed in
        guard let self = self, let popup = popup else { return }
        let payload = popup.view.content.payload
        self.remove { $0 === popup }
        if !closed { self.channel.invokeMethod("tap", arguments: payload) }
      }
      popups.append(popup)
      if popups.count > maxPopups { popups.removeFirst().panel.orderOut(nil) }
      popup.fade(to: 1)
    }
    arrange()
    NSSound(named: "Glass")?.play()
    if timer == nil {
      let timer = Timer(timeInterval: tick, repeats: true) { [weak self] _ in self?.age() }
      RunLoop.main.add(timer, forMode: .common)
      self.timer = timer
    }
  }

  private func remove(where matches: (Popup) -> Bool) {
    popups.filter(matches).forEach { $0.panel.orderOut(nil) }
    popups.removeAll(where: matches)
    arrange()
    if popups.isEmpty {
      timer?.invalidate()
      timer = nil
    }
  }

  @objc private func arrange() {
    guard let area = NSScreen.screens.first?.visibleFrame else { return }
    var top = area.maxY
    for popup in popups {
      let size = popup.view.content.image.size
      popup.panel.setFrame(
        NSRect(x: area.maxX - size.width, y: top - size.height, width: size.width, height: size.height), display: true)
      popup.panel.orderFrontRegardless()
      top -= popup.view.content.card.maxY
    }
  }

  private func age() {
    guard !popups.contains(where: { $0.hovered }) else { return }
    let anyInput = CGEventType(rawValue: ~0) ?? .mouseMoved
    guard CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: anyInput) < awayLimit else { return }
    for popup in popups where !popup.fading {
      popup.left -= tick
      if popup.left > 0 { continue }
      popup.fading = true
      popup.fade(to: 0) { [weak self, weak popup] in
        guard let popup = popup, popup.fading else { return }
        self?.remove { $0 === popup }
      }
    }
  }
}
