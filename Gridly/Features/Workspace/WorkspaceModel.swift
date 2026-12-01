import Foundation
import Observation

@MainActor
@Observable
internal final class WorkspaceModel {
  internal enum Endpoint: String, CaseIterable, Identifiable {
    case start = "A"
    case end = "B"

    internal var id: Self { self }
  }

  internal private(set) var session: ReferenceSession
  internal private(set) var start: PaperPoint?
  internal private(set) var end: PaperPoint?
  internal private(set) var viewportRevision = 0
  internal var selectedEndpoint: Endpoint = .start
  internal var grid: GridStyle = .thirds
  internal var opacity = 1.0

  internal init(session: ReferenceSession) {
    self.session = session
  }

  internal var measurement: Measurement? {
    guard let start, let end else { return nil }
    return Measurement(start: start, end: end, paper: session.paper)
  }

  internal var selectedPoint: PaperPoint? {
    selectedEndpoint == .start ? start : end
  }

  internal var instruction: String {
    if start == nil { return "Tap the photo to place point A." }
    if end == nil { return "Tap the photo to place point B." }
    return "Tap to move point \(selectedEndpoint.rawValue). Pinch to zoom for detail."
  }

  internal func placePoint(_ point: PaperPoint) {
    switch selectedEndpoint {
    case .start:
      start = point
      if end == nil { selectedEndpoint = .end }
    case .end:
      end = point
      if start == nil { selectedEndpoint = .start }
    }
  }

  internal func nudge(horizontal: Double, vertical: Double) {
    guard let point = selectedPoint else { return }
    // Nudge in physical millimetres, not screen pixels.
    let moved = PaperPoint(
      x: point.x + horizontal / session.paper.width,
      y: point.y + vertical / session.paper.height
    )
    switch selectedEndpoint {
    case .start: start = moved
    case .end: end = moved
    }
  }

  internal func clearMeasurement() {
    start = nil
    end = nil
    selectedEndpoint = .start
  }

  internal func applyCrop(_ adjustment: CropAdjustment) {
    session.adjustment = adjustment
    clearMeasurement()
    fitToScreen()
  }

  internal func fitToScreen() {
    viewportRevision += 1
  }
}
