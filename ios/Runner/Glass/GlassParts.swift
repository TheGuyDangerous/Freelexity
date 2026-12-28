import Flutter
import UIKit

enum GlassParts {
  static func register(with registrar: FlutterPluginRegistrar) {
    let messenger = registrar.messenger()
    let channel = FlutterMethodChannel(name: "freelexity/glass", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak registrar] call, result in
      switch call.method {
      case "isAvailable":
        if #available(iOS 26.0, *) { result(true) } else { result(false) }
      case "alert":
        GlassAlert.show(
          GlassLook(call.arguments), over: registrar?.viewController, done: { result($0) })
      case "menu":
        guard #available(iOS 26.0, *) else { return result(nil) }
        GlassMenuAnchor.show(
          GlassLook(call.arguments), over: registrar?.viewController?.view, done: { result($0) })
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    if #available(iOS 26.0, *) { registerViews(with: registrar) }
  }

  @available(iOS 26.0, *)
  private static func registerViews(with registrar: FlutterPluginRegistrar) {
    let parts: [String: GlassFactory.Make] = [
      "backstop": { _ in GlassBackstop() },
      "button": GlassButton.init(send:),
      "buttonBar": GlassButtonBar.init(send:),
      "colors": GlassColors.init(send:),
      "progress": { _ in GlassProgress() },
      "segments": GlassSegments.init(send:),
      "slider": GlassSlider.init(send:),
      "surface": { _ in GlassSurface() },
      "switch": GlassSwitch.init(send:),
      "tabs": GlassTabs.init(send:),
      "topEdge": { _ in GlassTopEdge() },
    ]
    for (name, make) in parts {
      let factory = GlassFactory(messenger: registrar.messenger(), make: make)
      registrar.register(factory, withId: "freelexity/glass_\(name)")
    }
  }
}
