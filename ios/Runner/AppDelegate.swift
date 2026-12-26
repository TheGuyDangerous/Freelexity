import AVFoundation
import Flutter
import UIKit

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
  }

  private func registerDeviceChannel(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "com.sannidhya.freelexity/device", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      guard call.method == "conditions" else {
        result(FlutterMethodNotImplemented)
        return
      }
      result([
        "thermal": self?.androidThermalStatus ?? 0,
        "batterySaver": ProcessInfo.processInfo.isLowPowerModeEnabled,
      ])
    }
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
