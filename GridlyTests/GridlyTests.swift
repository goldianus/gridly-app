import Foundation
import ImageIO
import PhotosUI
import SwiftUI
import Testing
import UIKit
import UniformTypeIdentifiers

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

  @Test @MainActor internal func paperSetupValidatesCustomSizeAndRotation() {
    let model = PaperSetupModel(loader: SystemPhotoLoader())
    model.preset = .custom
    model.customWidth = "148,5"
    model.customHeight = "210"
    #expect(model.paper?.width == 148.5)
    model.isLandscape = true
    #expect(model.paper?.height == 148.5)
    model.customHeight = "nan"
    #expect(model.paper == nil)
    model.customHeight = ""
    #expect(model.paper == nil)
  }

  @Test @MainActor internal func measurementLifecycleAndCropReset() throws {
    let model = WorkspaceModel(session: ReferenceSession(
      image: UIImage(), paper: .a4, adjustment: CropAdjustment()
    ))
    model.placePoint(PaperPoint(x: 0, y: 0))
    #expect(model.selectedEndpoint == .end)
    #expect(model.measurement == nil)
    model.placePoint(PaperPoint(x: 1, y: 0))
    #expect(model.measurement?.distanceMillimetres == 210)
    model.selectedEndpoint = .start
    model.nudge(horizontal: 0.1, vertical: 0)
    let distance = try #require(model.measurement?.distanceMillimetres)
    #expect(abs(distance - 209.9) < 0.000001)
    let original = model.measurement
    model.fitToScreen()
    model.grid = .eight
    model.opacity = 0.5
    #expect(model.measurement == original)
    model.applyCrop(CropAdjustment(zoom: 2))
    #expect(model.measurement == nil)
    #expect(model.start == nil && model.end == nil)
    #expect(model.selectedEndpoint == .start)
  }

  @Test @MainActor internal func pointNudgingClampsAtPaperEdges() {
    let model = WorkspaceModel(session: ReferenceSession(
      image: UIImage(), paper: .a4, adjustment: CropAdjustment()
    ))
    model.selectedEndpoint = .end
    model.placePoint(PaperPoint(x: 1, y: 1))
    model.selectedEndpoint = .end
    model.nudge(horizontal: 1, vertical: 1)
    #expect(model.end == PaperPoint(x: 1, y: 1))
    model.clearMeasurement()
    #expect(model.start == nil && model.end == nil)
  }

  @Test internal func corruptPhotoFailsWithRecoverableError() async {
    await #expect(throws: PhotoImportError.self) {
      try await PhotoDecoder().decode(Data("not an image".utf8))
    }
  }

  @Test @MainActor internal func imageDecoderAppliesEXIFOrientation() async throws {
    let renderer = UIGraphicsImageRenderer(size: CGSize(width: 40, height: 20))
    let image = renderer.image { context in
      UIColor.red.setFill()
      context.fill(CGRect(x: 0, y: 0, width: 40, height: 20))
    }
    let data = NSMutableData()
    let destination = try #require(CGImageDestinationCreateWithData(
      data, UTType.jpeg.identifier as CFString, 1, nil
    ))
    let cgImage = try #require(image.cgImage)
    CGImageDestinationAddImage(destination, cgImage, [kCGImagePropertyOrientation: 6] as CFDictionary)
    #expect(CGImageDestinationFinalize(destination))
    let decoded = try await PhotoDecoder().decode(data as Data)
    #expect(decoded.height == cgImage.width)
    #expect(decoded.width == cgImage.height)
  }

  @Test @MainActor internal func failedImportCanRetryAndCancellationLeavesIdleState() async {
    let loader = StubPhotoLoader(result: .failure(PhotoImportError.unreadable))
    let model = PaperSetupModel(loader: loader)
    let item = PhotosPickerItem(itemIdentifier: "test-photo")
    await model.importPhoto(item)
    if case .failed = model.importState {
      #expect(model.importedImage == nil)
    } else {
      Issue.record("A failed import must present a recoverable error.")
    }
    loader.result = .success(UIImage())
    await model.importPhoto(item)
    #expect(model.importedImage != nil)
    model.clearImport()
    loader.result = .failure(CancellationError())
    await model.importPhoto(item)
    if case .idle = model.importState {
      #expect(!model.isLoading)
    } else {
      Issue.record("Cancellation must not leave the loading indicator active.")
    }
  }

  @Test internal func loomisStepsAreOrderedAndBounded() {
    #expect(LoomisStep.allCases.count == 6)
    #expect(LoomisStep.sphere.previous == nil)
    #expect(LoomisStep.check.next == nil)
    for step in LoomisStep.allCases.dropLast() {
      #expect(step.next?.previous == step)
      #expect(!step.observation.isEmpty && !step.paperAction.isEmpty)
    }
  }

  @Test internal func loomisCircleUsesPhysicalPaperDimensions() throws {
    for paper in [PaperSize.a4, PaperSize.a4.rotated()] {
      let alignment = LoomisAlignment()
      let sphere = try #require(LoomisGeometry(alignment: alignment, paper: paper).strokes.first)
      for point in sphere.points {
        let distance = hypot(
          (point.x - alignment.center.x) * paper.width,
          (point.y - alignment.center.y) * paper.height
        )
        #expect(abs(distance - 210 * alignment.radius) < 0.000001)
      }
    }
  }

  @Test internal func loomisThirdsStartEqualButCanFollowTheSubject() {
    var alignment = LoomisAlignment()
    let initial = LoomisGeometry(alignment: alignment, paper: .a4).labels.map(\.point.y)
    #expect(abs((initial[1] - initial[0]) - (initial[2] - initial[1])) < 0.000001)
    #expect(abs((initial[2] - initial[1]) - (initial[3] - initial[2])) < 0.000001)
    alignment.lowerFace = 0.9
    let adjusted = LoomisGeometry(alignment: alignment, paper: .a4).labels.map(\.point.y)
    #expect(adjusted[0...2] == initial[0...2])
    #expect(adjusted[3] > initial[3])
  }

  @Test internal func loomisProjectionMirrorsFacingAndDoesNotClampAtEdges() {
    var right = LoomisAlignment()
    right.yaw = 40
    var left = right
    left.yaw = -40
    let rightLabels = LoomisGeometry(alignment: right, paper: .a4).labels
    let leftLabels = LoomisGeometry(alignment: left, paper: .a4).labels
    for (rightLabel, leftLabel) in zip(rightLabels, leftLabels) {
      #expect(abs(rightLabel.point.x + leftLabel.point.x - 1) < 0.000001)
      #expect(abs(rightLabel.point.y - leftLabel.point.y) < 0.000001)
    }
    right.center = PaperPoint(x: 0, y: 0)
    let outside = LoomisGeometry(alignment: right, paper: .a4).strokes[0].points
    #expect(outside.contains { $0.x < 0 })
    #expect(outside.contains { $0.y < 0 })
  }

  @Test internal func loomisGeometryIsFiniteAtExtremeAnglesAndInvalidInputs() {
    var alignment = LoomisAlignment()
    alignment.pitch = 40
    alignment.roll = -90
    alignment.radius = .nan
    alignment.forehead = .infinity
    for yaw in [-90.0, 0, 90] {
      alignment.yaw = yaw
      let geometry = LoomisGeometry(alignment: alignment, paper: .a4)
      #expect(geometry.strokes.flatMap(\.points).allSatisfy { $0.x.isFinite && $0.y.isFinite })
      #expect(geometry.strokes(through: .sphere).count == 1)
      #expect(geometry.strokes(through: .check).count == geometry.strokes.count)
    }
  }

  @Test internal func loomisHairlineStaysOnTheCranialBallWhenTurned() throws {
    var alignment = LoomisAlignment()
    for yaw in [-90.0, -40, 0, 40, 90] {
      for pitch in [-40.0, 0, 40] {
        alignment.yaw = yaw
        alignment.pitch = pitch
        let geometry = LoomisGeometry(alignment: alignment, paper: .a4)
        let hairline = try #require(geometry.strokes.first { $0.step == .thirds })
        for point in hairline.points {
          let distance = hypot(
            (point.x - alignment.center.x) * 210,
            (point.y - alignment.center.y) * 297
          )
          #expect(distance <= 210 * alignment.radius + 0.000001)
        }
      }
    }
  }

  @Test @MainActor internal func loomisAlignmentDoesNotPlaceMeasurementPoints() {
    let model = WorkspaceModel(session: ReferenceSession(
      image: UIImage(), paper: .a4, adjustment: CropAdjustment()
    ))
    model.mode = .loomis
    model.handleCanvasTap(PaperPoint(x: 0.3, y: 0.4))
    #expect(model.alignment.center == PaperPoint(x: 0.3, y: 0.4))
    #expect(model.start == nil && model.end == nil)
    #expect(model.isGuideVisible)
    model.loomisStep = .thirds
    model.mode = .measure
    model.handleCanvasTap(PaperPoint(x: 0, y: 0))
    model.handleCanvasTap(PaperPoint(x: 1, y: 0))
    #expect(model.measurement?.distanceMillimetres == 210)
    model.fitToScreen()
    #expect(model.loomisStep == .thirds)
    #expect(model.alignment.center == PaperPoint(x: 0.3, y: 0.4))
    model.mode = .loomis
    model.resetAlignment()
    #expect(model.loomisStep == .thirds)
    #expect(model.measurement?.distanceMillimetres == 210)
    model.applyCrop(CropAdjustment(zoom: 2))
    #expect(model.loomisStep == .sphere)
    #expect(model.alignment == LoomisAlignment())
    #expect(model.measurement == nil)
  }
}

@MainActor
private final class StubPhotoLoader: PhotoLoading {
  internal var result: Result<UIImage, any Error>

  internal init(result: Result<UIImage, any Error>) {
    self.result = result
  }

  internal func load(_ item: PhotosPickerItem) async throws -> UIImage {
    try result.get()
  }
}
