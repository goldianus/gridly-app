import UIKit

internal struct CropAdjustment: Equatable {
  internal var zoom = 1.0
  internal var horizontalPosition = 0.5
  internal var verticalPosition = 0.5

  internal func crop(image: UIImage, paper: PaperSize) -> ReferenceCrop? {
    ReferenceCrop.make(
      imageAspectRatio: image.size.width / image.size.height,
      paper: paper,
      zoom: zoom,
      horizontalPosition: horizontalPosition,
      verticalPosition: verticalPosition
    )
  }
}

internal struct ReferenceSession {
  internal let image: UIImage
  internal let paper: PaperSize
  internal var adjustment: CropAdjustment

  internal var crop: ReferenceCrop? { adjustment.crop(image: image, paper: paper) }
}
