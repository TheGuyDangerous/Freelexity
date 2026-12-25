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
  }

  /// See lib/services/audio_session.dart.
  private func registerAudioSessionChannel(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "freelexity/audio_session", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      guard call.method == "release" else {
        result(FlutterMethodNotImplemented)
        return
      }
      // It can take a moment, which must not block the screen.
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
