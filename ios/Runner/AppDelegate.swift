import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var notificationChannel: FlutterMethodChannel?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    let result = super.application(application, didFinishLaunchingWithOptions: launchOptions)
    
    // Set notification delegate
    UNUserNotificationCenter.current().delegate = self
    
    return result
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    
    // Set up notification channel
    guard let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "NotificationPlugin") else { return }
    let messenger = registrar.messenger()
    notificationChannel = FlutterMethodChannel(
      name: "com.brainrot/notifications",
      binaryMessenger: messenger
    )
    
    notificationChannel?.setMethodCallHandler { [weak self] call, result in
      switch call.method {
      case "requestPermission":
        self?.requestNotificationPermission(result: result)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }
  
  // MARK: - Permission Request
  
  private func requestNotificationPermission(result: @escaping FlutterResult) {
    UNUserNotificationCenter.current().requestAuthorization(
      options: [.alert, .badge, .sound]
    ) { granted, _ in
      DispatchQueue.main.async {
        if granted {
          UIApplication.shared.registerForRemoteNotifications()
        }
        result(granted)
      }
    }
  }
}
