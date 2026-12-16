import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    let controller = window!.rootViewController as! FlutterViewController
    let channel = FlutterMethodChannel(name: "training/scenario", binaryMessenger: controller.binaryMessenger)
    let queue = DispatchQueue(label: "training.scenario.store")
    channel.setMethodCallHandler { call, reply in
      queue.async {
        do {
          let manager = FileManager.default
          let directory = try manager.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                          appropriateFor: nil, create: true)
          var file = directory.appendingPathComponent("training-v1.json")
          switch call.method {
          case "read":
            let data = manager.fileExists(atPath: file.path) ? try String(contentsOf: file, encoding: .utf8) : nil
            reply(data)
          case "write":
            guard let data = call.arguments as? String else {
              reply(FlutterError(code: "invalid", message: "Missing scenario", details: nil))
              return
            }
            try data.write(to: file, atomically: true, encoding: .utf8)
            var values = URLResourceValues()
            values.isExcludedFromBackup = true
            try file.setResourceValues(values)
            reply(nil)
          default:
            reply(FlutterMethodNotImplemented)
          }
        } catch {
          reply(FlutterError(code: "storage", message: "Cannot access the local scenario.", details: nil))
        }
      }
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
