import AVFoundation
import Flutter
import ImageIO
import PhotosUI
import UIKit
import UniformTypeIdentifiers

@main
@objc class AppDelegate: FlutterAppDelegate {
  private var pendingReportPhoto: FlutterResult?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    let launched = super.application(application, didFinishLaunchingWithOptions: launchOptions)
    if let controller = window?.rootViewController as? FlutterViewController {
      FlutterMethodChannel(
        name: "medblocks/camera_permission",
        binaryMessenger: controller.binaryMessenger
      ).setMethodCallHandler { call, result in
        switch call.method {
        case "isGranted":
          result(AVCaptureDevice.authorizationStatus(for: .video) == .authorized)
        case "request":
          AVCaptureDevice.requestAccess(for: .video) { granted in
            DispatchQueue.main.async { result(granted) }
          }
        default:
          result(FlutterMethodNotImplemented)
        }
      }
      FlutterMethodChannel(
        name: "medblocks/report_photo",
        binaryMessenger: controller.binaryMessenger
      ).setMethodCallHandler { [weak self, weak controller] call, result in
        guard call.method == "pick" else {
          result(FlutterMethodNotImplemented)
          return
        }
        guard let self = self, let controller = controller else {
          result(FlutterError(
            code: "photo_picker_unavailable",
            message: "The photo picker is unavailable.",
            details: nil
          ))
          return
        }
        self.openReportPhotoPicker(from: controller, result: result)
      }
    }
    return launched
  }

  private func openReportPhotoPicker(
    from controller: FlutterViewController,
    result: @escaping FlutterResult
  ) {
    guard pendingReportPhoto == nil else {
      result(FlutterError(
        code: "request_in_progress",
        message: "Photo selection is already in progress.",
        details: nil
      ))
      return
    }
    guard controller.viewIfLoaded?.window != nil, controller.presentedViewController == nil else {
      result(FlutterError(
        code: "photo_picker_unavailable",
        message: "The photo picker is unavailable.",
        details: nil
      ))
      return
    }
    pendingReportPhoto = result

    if #available(iOS 14, *) {
      var config = PHPickerConfiguration()
      config.filter = .images
      config.selectionLimit = 1
      config.preferredAssetRepresentationMode = .compatible
      let picker = PHPickerViewController(configuration: config)
      picker.delegate = self
      controller.present(picker, animated: true)
    } else {
      let picker = UIDocumentPickerViewController(documentTypes: ["public.image"], in: .import)
      picker.allowsMultipleSelection = false
      picker.delegate = self
      controller.present(picker, animated: true)
    }
  }

  private func finishReportPhoto(_ value: Any?) {
    let reply = pendingReportPhoto
    pendingReportPhoto = nil
    reply?(value)
  }
}

private enum ReportPhotoAttachment {
  private static let maxBytes = 5 * 1024 * 1024

  static func read(at url: URL) -> Any {
    let data: Data
    do {
      let file = try FileHandle(forReadingFrom: url)
      defer { file.closeFile() }
      if #available(iOS 13.4, *) {
        data = try file.read(upToCount: maxBytes + 1) ?? Data()
      } else {
        data = file.readData(ofLength: maxBytes + 1)
      }
    } catch {
      return readFailed
    }
    guard data.count <= maxBytes else {
      return tooLarge
    }
    guard let source = CGImageSourceCreateWithData(data as CFData, nil),
          CGImageSourceGetCount(source) > 0,
          let type = CGImageSourceGetType(source) else {
      return unsupported
    }

    switch type as String {
    case "public.jpeg":
      return payload(data, extension: "jpg")
    case "public.png":
      return payload(data, extension: "png")
    case "org.webmproject.webp":
      return payload(data, extension: "webp")
    default:
      let options: [String: Any] = [
        kCGImageSourceCreateThumbnailFromImageAlways as String: true,
        kCGImageSourceCreateThumbnailWithTransform as String: true,
        kCGImageSourceThumbnailMaxPixelSize as String: 1800,
      ]
      guard let thumbnail = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary),
            let jpeg = UIImage(cgImage: thumbnail).jpegData(compressionQuality: 0.84) else {
        return unsupported
      }
      guard jpeg.count <= maxBytes else { return tooLarge }
      return payload(jpeg, extension: "jpg")
    }
  }

  private static func payload(_ data: Data, extension suffix: String) -> [String: Any] {
    ["name": "report-photo.\(suffix)", "bytes": FlutterStandardTypedData(bytes: data)]
  }

  static var readFailed: FlutterError {
    FlutterError(code: "photo_read_failed", message: "The selected photo could not be read.", details: nil)
  }

  private static var tooLarge: FlutterError {
    FlutterError(code: "photo_too_large", message: "The photo must be 5 MB or less.", details: nil)
  }

  private static var unsupported: FlutterError {
    FlutterError(code: "photo_unsupported", message: "Choose a JPEG, PNG or WebP image.", details: nil)
  }
}

@available(iOS 14, *)
extension AppDelegate: PHPickerViewControllerDelegate {
  func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
    picker.dismiss(animated: true)
    guard let provider = results.first?.itemProvider else {
      finishReportPhoto(nil)
      return
    }

    let compatibleTypes = [UTType.jpeg.identifier, UTType.png.identifier, "org.webmproject.webp"]
    let type = compatibleTypes.first(where: provider.hasItemConformingToTypeIdentifier)
      ?? UTType.image.identifier
    provider.loadFileRepresentation(forTypeIdentifier: type) { [weak self] url, _ in
      // The provider keeps this temporary file only until the callback returns.
      let value = url.map { ReportPhotoAttachment.read(at: $0) } ?? ReportPhotoAttachment.readFailed
      DispatchQueue.main.async { self?.finishReportPhoto(value) }
    }
  }
}

extension AppDelegate: UIDocumentPickerDelegate {
  func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
    finishReportPhoto(nil)
  }

  func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
    guard let url = urls.first else {
      finishReportPhoto(nil)
      return
    }
    DispatchQueue.global(qos: .userInitiated).async { [weak self] in
      let value = ReportPhotoAttachment.read(at: url)
      DispatchQueue.main.async { self?.finishReportPhoto(value) }
    }
  }
}
