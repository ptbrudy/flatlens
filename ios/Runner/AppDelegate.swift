import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    IncomingFile.shared.attach(engineBridge.applicationRegistrar.messenger())
  }
}

/// Hands files opened from other apps to Dart (see IncomingFileService).
final class IncomingFile {
  static let shared = IncomingFile()

  private var channel: FlutterMethodChannel?
  private var pendingPath: String?

  func attach(_ messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "flatlens/incoming_file", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      guard call.method == "take" else {
        result(FlutterMethodNotImplemented)
        return
      }
      result(self?.pendingPath)
      self?.pendingPath = nil
    }
    self.channel = channel
  }

  func receive(_ url: URL) {
    guard url.isFileURL else { return }
    let scoped = url.startAccessingSecurityScopedResource()
    defer { if scoped { url.stopAccessingSecurityScopedResource() } }
    let target = FileManager.default.temporaryDirectory
      .appendingPathComponent(UUID().uuidString)
      .appendingPathExtension("flatlens")
    do {
      try FileManager.default.copyItem(at: url, to: target)
      pendingPath = target.path
      channel?.invokeMethod("ready", arguments: nil)
    } catch {
      channel?.invokeMethod("failed", arguments: nil)
    }
  }
}
