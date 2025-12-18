import UIKit
import Flutter
import FirebaseCore
import FirebaseAuth
import FirebaseMessaging

@UIApplicationMain
class AppDelegate: FlutterAppDelegate {

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {

    FirebaseApp.configure()
    GeneratedPluginRegistrant.register(with: self)

    UNUserNotificationCenter.current().delegate = self
    Messaging.messaging().delegate = self

    application.registerForRemoteNotifications()

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func application(_ application: UIApplication,
       didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
      print("📌 APNs Device Token Received: \(deviceToken.map { String(format: "%02.2hhx", $0) }.joined())")
      Messaging.messaging().apnsToken = deviceToken
  }
}
