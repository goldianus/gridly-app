import ImageIO
import PhotosUI
import SwiftUI

@MainActor
internal protocol PhotoLoading {
  func load(_ item: PhotosPickerItem) async throws -> UIImage
}

internal enum PhotoImportError: LocalizedError {
  case unreadable

  internal var errorDescription: String? {
    "This photo could not be opened. Try another image or download it from iCloud first."
  }
}

internal struct SystemPhotoLoader: PhotoLoading {
  private let decoder = PhotoDecoder()

  internal func load(_ item: PhotosPickerItem) async throws -> UIImage {
    guard let data = try await item.loadTransferable(type: Data.self) else {
      throw PhotoImportError.unreadable
    }
    try Task.checkCancellation()
    let image = try await decoder.decode(data)
    try Task.checkCancellation()
    return UIImage(cgImage: image)
  }
}

/// Bounds decoded memory and applies EXIF rotation, including mirrored camera images.
internal actor PhotoDecoder {
  internal func decode(_ data: Data) throws -> CGImage {
    try Task.checkCancellation()
    let options: [CFString: Any] = [
      kCGImageSourceCreateThumbnailFromImageAlways: true,
      kCGImageSourceCreateThumbnailWithTransform: true,
      kCGImageSourceThumbnailMaxPixelSize: 2400,
      kCGImageSourceShouldCacheImmediately: true,
    ]
    guard let source = CGImageSourceCreateWithData(data as CFData, nil),
          let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
    else {
      throw PhotoImportError.unreadable
    }
    return image
  }
}
