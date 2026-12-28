import Flutter
import UIKit

enum GlassParts {
  static func register(with registrar: FlutterPluginRegistrar) {
    let messenger = registrar.messenger()
    let channel = FlutterMethodChannel(name: "freelexity/glass", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      guard call.method == "isAvailable" else { return result(FlutterMethodNotImplemented) }
      if #available(iOS 26.0, *) { result(true) } else { result(false) }
    }
    if #available(iOS 26.0, *) { registerViews(with: registrar) }
  }

  @available(iOS 26.0, *)
  private static func registerViews(with registrar: FlutterPluginRegistrar) {
    let parts: [String: GlassFactory.Make] = [
      "backstop": { _ in GlassBackstop() },
      "button": GlassButton.init(send:),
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
