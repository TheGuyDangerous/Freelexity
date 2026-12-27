import AVFoundation
import Flutter
import UIKit
import background_downloader

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    registerAudioSessionChannel(with: engineBridge.applicationRegistrar.messenger())
    registerDeviceChannel(with: engineBridge.applicationRegistrar.messenger())
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "GlassParts") {
      GlassParts.register(with: registrar)
    }
  }

  override func application(
    _ application: UIApplication,
    handleEventsForBackgroundURLSession identifier: String,
    completionHandler: @escaping () -> Void
  ) {
    if BDPlugin.handleEventsForBackgroundURLSession(
      identifier: identifier, completionHandler: completionHandler)
    {
      return
    }
    super.application(
      application, handleEventsForBackgroundURLSession: identifier,
      completionHandler: completionHandler)
  }

  private func registerDeviceChannel(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "com.sannidhya.freelexity/device", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      switch call.method {
      case "conditions":
        result([
          "thermal": self?.androidThermalStatus ?? 0,
          "batterySaver": ProcessInfo.processInfo.isLowPowerModeEnabled,
        ])
      case "freeBytes":
        result(self?.freeBytes)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private var freeBytes: Int64? {
    let home = URL(fileURLWithPath: NSHomeDirectory())
    let key = URLResourceKey.volumeAvailableCapacityForImportantUsageKey
    let values = try? home.resourceValues(forKeys: [key])
    return values?.volumeAvailableCapacityForImportantUsage
  }

  private var androidThermalStatus: Int {
    switch ProcessInfo.processInfo.thermalState {
    case .fair: return 1
    case .serious: return 2
    case .critical: return 4
    default: return 0
    }
  }

  private func registerAudioSessionChannel(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "freelexity/audio_session", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      guard call.method == "release" else {
        result(FlutterMethodNotImplemented)
        return
      }
      DispatchQueue.global(qos: .userInitiated).async {
        var failure: FlutterError?
        do {
          try AVAudioSession.sharedInstance().setActive(
            false, options: .notifyOthersOnDeactivation)
        } catch {
          failure = FlutterError(
            code: "release", message: error.localizedDescription, details: nil)
        }
        DispatchQueue.main.async { result(failure) }
      }
    }
  }
}
