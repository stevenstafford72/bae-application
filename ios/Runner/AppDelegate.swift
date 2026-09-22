import Flutter
import UIKit
import MessageUI

@main
@objc class AppDelegate: FlutterAppDelegate, MFMessageComposeViewControllerDelegate {

  private var pendingResult: FlutterResult?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)

    DispatchQueue.main.async { [weak self] in
      self?.setupMessagingChannel()
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  private func setupMessagingChannel() {
    guard let controller = UIApplication.shared.connectedScenes
      .compactMap({ ($0 as? UIWindowScene)?.keyWindow })
      .first?.rootViewController as? FlutterViewController else {
      // Window isn't ready yet — try again shortly instead of giving up
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
        self?.setupMessagingChannel()
      }
      return
    }

    let messageChannel = FlutterMethodChannel(
      name: "com.bae.app/messaging",
      binaryMessenger: controller.binaryMessenger
    )

    messageChannel.setMethodCallHandler { [weak self] (call, result) in
      guard call.method == "showMessageCompose" else {
        result(FlutterMethodNotImplemented)
        return
      }

      guard let args = call.arguments as? [String: Any],
            let recipient = args["recipient"] as? String else {
        result(FlutterError(code: "INVALID_ARGS", message: "Missing recipient", details: nil))
        return
      }

      let body = args["body"] as? String ?? ""
      self?.presentMessageCompose(recipient: recipient, body: body, result: result)
    }
  }

  private func presentMessageCompose(
    recipient: String,
    body: String,
    result: @escaping FlutterResult
  ) {
    guard MFMessageComposeViewController.canSendText() else {
      result(FlutterError(code: "CANNOT_SEND", message: "This device can't send texts", details: nil))
      return
    }

    guard let topController = UIApplication.shared.connectedScenes
      .compactMap({ ($0 as? UIWindowScene)?.keyWindow })
      .first?.rootViewController else {
      result(FlutterError(code: "NO_CONTROLLER", message: "Could not find a screen to show the sheet on", details: nil))
      return
    }

    let composeVC = MFMessageComposeViewController()
    composeVC.recipients = [recipient]
    composeVC.body = body
    composeVC.messageComposeDelegate = self

    pendingResult = result
    topController.present(composeVC, animated: true, completion: nil)
  }

  func messageComposeViewController(
    _ controller: MFMessageComposeViewController,
    didFinishWith result: MessageComposeResult
  ) {
    controller.dismiss(animated: true, completion: nil)

    switch result {
    case .sent:
      pendingResult?("sent")
    case .cancelled:
      pendingResult?("cancelled")
    case .failed:
      pendingResult?("failed")
    @unknown default:
      pendingResult?("unknown")
    }
    pendingResult = nil
  }
}