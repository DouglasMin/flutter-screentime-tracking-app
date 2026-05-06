import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {

  // MARK: - FlutterAppDelegate

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    UNUserNotificationCenter.current().delegate = self
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  // MARK: - FlutterImplicitEngineDelegate
  //
  // Per the official Flutter UISceneDelegate migration guide, plugin and
  // method-channel registration moves out of `didFinishLaunchingWithOptions`
  // and into `didInitializeImplicitFlutterEngine`. The recommended messenger
  // is `engineBridge.applicationRegistrar.messenger()`.
  // Reference: https://docs.flutter.dev/release/breaking-changes/uiscenedelegate

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    let messenger = engineBridge.applicationRegistrar.messenger()
    let notificationChannel = FlutterMethodChannel(
      name: "com.brainrot/notifications",
      binaryMessenger: messenger
    )
    notificationChannel.setMethodCallHandler { call, result in
      switch call.method {
      case "requestPermission":
        Self.requestNotificationPermission(result: result)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  // MARK: - UNUserNotificationCenter
  //
  // Apple's official authorization API. The system surfaces its own permission
  // sheet — no `Info.plist` usage description is required.
  // Reference: https://developer.apple.com/documentation/usernotifications/asking-permission-to-use-notifications

  private static func requestNotificationPermission(result: @escaping FlutterResult) {
    UNUserNotificationCenter.current().requestAuthorization(
      options: [.alert, .badge, .sound]
    ) { granted, error in
      DispatchQueue.main.async {
        if let error = error {
          NSLog("[Brainrot] requestAuthorization failed: \(error.localizedDescription)")
        }
        if granted {
          UIApplication.shared.registerForRemoteNotifications()
        }
        result(granted)
      }
    }
  }
}
