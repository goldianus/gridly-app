import Foundation

/// Coordinates in the orientation-corrected source image, independent of display pixels.
internal struct ReferenceCrop: Equatable, Sendable {
  internal let x: Double
  internal let y: Double
  internal let width: Double
  internal let height: Double

  internal static func make(
    imageAspectRatio: Double,
    paper: PaperSize,
    zoom: Double = 1,
    horizontalPosition: Double = 0.5,
    verticalPosition: Double = 0.5
  ) -> Self? {
    guard imageAspectRatio.isFinite, imageAspectRatio > 0, zoom.isFinite else {
      return nil
    }
    let boundedZoom = min(max(zoom, 1), 4)
    let width = min(1, paper.aspectRatio / imageAspectRatio) / boundedZoom
    let height = min(1, imageAspectRatio / paper.aspectRatio) / boundedZoom
    let position = PaperPoint(x: horizontalPosition, y: verticalPosition)
    return Self(
      x: (1 - width) * position.x,
      y: (1 - height) * position.y,
      width: width,
      height: height
    )
  }
}
