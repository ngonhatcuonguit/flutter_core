import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let storeQueue = DispatchQueue(label: "training.scenario.store")

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    BankSceneDelegate.bind(engineBridge.applicationRegistrar.messenger())
    // The scene owns the window. Register storage with the engine before Dart reads it.
    let channel = FlutterMethodChannel(
      name: "training/scenario",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    // Resolve the symbols once using the SF Symbols available on this iPhone.
    let symbols = FlutterMethodChannel(
      name: "training/symbols",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    symbols.setMethodCallHandler { call, reply in
      guard call.method == "render", let names = call.arguments as? [String] else {
        reply(FlutterMethodNotImplemented)
        return
      }
      let config = UIImage.SymbolConfiguration(pointSize: 20, weight: .regular)
      var images = [String: FlutterStandardTypedData]()
      for name in names {
        guard let image = UIImage(systemName: name, withConfiguration: config) else { continue }
        let renderer = UIGraphicsImageRenderer(size: image.size)
        let data = renderer.pngData { _ in image.draw(at: .zero) }
        images[name] = FlutterStandardTypedData(bytes: data)
      }
      reply(images)
    }
    let share = FlutterMethodChannel(
      name: "training/share",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    share.setMethodCallHandler { call, reply in
      guard call.method == "present", let name = call.arguments as? String else {
        reply(FlutterMethodNotImplemented)
        return
      }
      let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        .first { $0.activationState == .foregroundActive }
      guard var presenter = scene?.windows.first(where: { $0.isKeyWindow })?.rootViewController else {
        reply(FlutterError(code: "unavailable", message: nil, details: nil))
        return
      }
      while let presented = presenter.presentedViewController { presenter = presented }
      let sheet = UIActivityViewController(activityItems: [name], applicationActivities: nil)
      if let popover = sheet.popoverPresentationController {
        popover.sourceView = presenter.view
        popover.sourceRect = CGRect(x: presenter.view.bounds.midX, y: presenter.view.bounds.midY,
                                    width: 1, height: 1)
        popover.permittedArrowDirections = []
      }
      presenter.present(sheet, animated: true) { reply(nil) }
    }
    let queue = storeQueue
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
  }
}

// With a single scene, a cold quick action can arrive before the first
// Flutter frame. Hand it off once when the root navigator is ready.
final class BankSceneDelegate: FlutterSceneDelegate {
  private static var channel: FlutterMethodChannel?
  private static var ready = false
  private static var pending = false

  static func bind(_ messenger: FlutterBinaryMessenger) {
    ready = false
    channel = FlutterMethodChannel(name: "training/shortcuts", binaryMessenger: messenger)
    channel?.setMethodCallHandler { call, reply in
      guard call.method == "ready" else {
        reply(FlutterMethodNotImplemented)
        return
      }
      ready = true
      reply(pending)
      pending = false
    }
  }

  private func handle(_ item: UIApplicationShortcutItem) -> Bool {
    guard item.type == Bundle.main.bundleIdentifier! + ".edit" else { return false }
    if Self.ready {
      Self.channel?.invokeMethod("edit", arguments: nil)
    } else {
      Self.pending = true
    }
    return true
  }

  override func scene(_ scene: UIScene, willConnectTo session: UISceneSession,
                      options connectionOptions: UIScene.ConnectionOptions) {
    super.scene(scene, willConnectTo: session, options: connectionOptions)
    if let item = connectionOptions.shortcutItem { _ = handle(item) }
  }

  override func windowScene(_ windowScene: UIWindowScene,
                            performActionFor shortcutItem: UIApplicationShortcutItem,
                            completionHandler: @escaping (Bool) -> Void) {
    completionHandler(handle(shortcutItem))
  }
}
