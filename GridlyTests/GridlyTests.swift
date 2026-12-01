import Foundation
import Testing

@testable import Gridly

internal struct GridlyTests {
  @Test internal func paperRejectsInvalidDimensions() {
    for width in [0, -10, 2001, Double.infinity, Double.nan] {
      #expect(PaperSize(width: width, height: 297) == nil)
      #expect(PaperSize(width: 210, height: width) == nil)
    }
    #expect(PaperSize(width: 10, height: 2000) != nil)
    #expect(PaperSize.a4.rotated().width == 297)
  }

  @Test internal func horizontalAndVerticalDistancesUseDifferentPaperAxes() {
    let measurement = Measurement(
      start: PaperPoint(x: 0.25, y: 0.25),
      end: PaperPoint(x: 0.75, y: 0.75),
      paper: .a4
    )
    #expect(measurement.horizontalMillimetres == 105)
    #expect(measurement.verticalMillimetres == 148.5)
    #expect(abs(measurement.distanceMillimetres - hypot(105, 148.5)) < 0.000001)
    #expect(measurement.horizontalFraction == 0.5)
    #expect(measurement.verticalFraction == 0.5)
  }

  @Test internal func customPaperUsesPhysicalDiagonalNotNormalizedDiagonal() throws {
    let paper = try #require(PaperSize(width: 300, height: 400))
    let result = Measurement(
      start: PaperPoint(x: 0, y: 0), end: PaperPoint(x: 1, y: 1), paper: paper
    )
    #expect(result.distanceMillimetres == 500)
    #expect(result.distanceToWidthRatio > 1)
    let reversed = Measurement(start: result.end, end: result.start, paper: paper)
    #expect(reversed.distanceMillimetres == result.distanceMillimetres)
    let zero = Measurement(start: result.start, end: result.start, paper: paper)
    #expect(zero.distanceMillimetres == 0)
  }

  @Test(arguments: [0.5, 1, 4.0 / 3, 3.0])
  internal func cropPreservesPaperRatioAndStaysInsideImage(imageRatio: Double) throws {
    for paper in [PaperSize.a4, PaperSize.a4.rotated()] {
      for zoom in [1.0, 2, 4] {
        for position in [0.0, 0.5, 1] {
          let crop = try #require(ReferenceCrop.make(
            imageAspectRatio: imageRatio, paper: paper, zoom: zoom,
            horizontalPosition: position, verticalPosition: position
          ))
          #expect(abs(crop.width * imageRatio / crop.height - paper.aspectRatio) < 0.000001)
          #expect(crop.x >= 0 && crop.y >= 0)
          #expect(crop.x + crop.width <= 1.000001)
          #expect(crop.y + crop.height <= 1.000001)
        }
      }
    }
  }

  @Test internal func cropRejectsInvalidImageAndClampsControls() throws {
    #expect(ReferenceCrop.make(imageAspectRatio: 0, paper: .a4) == nil)
    #expect(ReferenceCrop.make(imageAspectRatio: .infinity, paper: .a4) == nil)
    let crop = try #require(ReferenceCrop.make(
      imageAspectRatio: 1, paper: .a4, zoom: -1,
      horizontalPosition: -2, verticalPosition: 5
    ))
    #expect(crop.x == 0)
    #expect(crop.height == 1)
  }
}
