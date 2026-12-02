import Foundation

internal struct LoomisAlignment: Equatable, Sendable {
  internal var center = PaperPoint(x: 0.5, y: 0.4)
  /// Radius as a fraction of the paper's shorter physical dimension.
  internal var radius = 0.27
  internal var yaw = 0.0
  internal var pitch = 0.0
  internal var roll = 0.0
  internal var forehead = 2.0 / 3
  internal var nose = 2.0 / 3
  internal var lowerFace = 2.0 / 3
  internal var jawWidth = 0.65
}

/// Unclamped coordinates: guides that cross a paper edge must be clipped, not deformed.
internal struct GuidePoint: Equatable, Sendable {
  internal let x: Double
  internal let y: Double
}

internal struct GuideStroke: Sendable {
  internal let step: LoomisStep
  internal let points: [GuidePoint]
  internal var isClosed = false
}

internal struct GuideLabel: Sendable {
  internal let text: String
  internal let point: GuidePoint
}

/// A simplified construction, not a face detector or a fitted anatomical model.
internal struct LoomisGeometry {
  internal let strokes: [GuideStroke]
  internal let labels: [GuideLabel]

  internal init(alignment: LoomisAlignment, paper: PaperSize) {
    let projection = Projection(alignment: alignment, paper: paper)
    let forehead = Self.bounded(alignment.forehead, range: 0.35...0.95, fallback: 2.0 / 3)
    let nose = Self.bounded(alignment.nose, range: 0.35...0.95, fallback: 2.0 / 3)
    let lowerFace = Self.bounded(alignment.lowerFace, range: 0.35...0.95, fallback: 2.0 / 3)
    let jawWidth = Self.bounded(alignment.jawWidth, range: 0.35...0.85, fallback: 0.65)
    let chin = nose + lowerFace
    let sideRadius = 2.0 / 3
    let sidePosition = sqrt(1 - sideRadius * sideRadius)
    let angles = (0...72).map { Double($0) * 2 * .pi / 72 }

    // A sphere's silhouette remains circular under yaw/pitch.
    var paths = [GuideStroke(
      step: .sphere,
      points: angles.map { projection.onPaper(x: cos($0), y: sin($0)) },
      isClosed: true
    )]
    let sides: [Double] = abs(projection.yaw) < 0.01
      ? [-1, 1] : [projection.yaw > 0 ? -1 : 1]
    for side in sides {
      paths.append(GuideStroke(
        step: .sidePlane,
        points: angles.map {
          projection.project(
            x: side * sidePosition, y: sin($0) * sideRadius, z: cos($0) * sideRadius
          )
        },
        isClosed: true
      ))
    }

    let upperAxis = (0...24).map { index in
      let y = -1 + Double(index) / 24
      return projection.project(x: 0, y: y, z: sqrt(max(0, 1 - y * y)))
    }
    paths.append(GuideStroke(step: .axes, points: upperAxis + [
      projection.project(x: 0, y: nose, z: 0.95),
      projection.project(x: 0, y: chin, z: 0.8),
    ]))
    let brow = (-24...24).map { index in
      let x = Double(index) / 24
      return projection.project(x: x, y: 0, z: sqrt(max(0, 1 - x * x)))
    }
    paths.append(GuideStroke(step: .axes, points: brow))
    let hairRadius = sqrt(1 - forehead * forehead)
    let hairline = (-24...24).map { index in
      let x = hairRadius * Double(index) / 24
      return projection.project(
        x: x, y: -forehead, z: sqrt(max(0, hairRadius * hairRadius - x * x))
      )
    }
    paths.append(GuideStroke(step: .thirds, points: hairline))
    paths.append(GuideStroke(step: .thirds, points: Self.faceLine(
      y: nose, width: jawWidth, depth: 0.95, projection: projection
    )))
    paths.append(GuideStroke(step: .thirds, points: Self.faceLine(
      y: chin, width: 0.23, depth: 0.8, projection: projection
    )))
    let jaw: [(Double, Double, Double)] = [
      (-sidePosition, 0.25, 0),
      (-jawWidth, nose + lowerFace * 0.3, 0.35),
      (-0.23, chin, 0.8),
      (0.23, chin, 0.8),
      (jawWidth, nose + lowerFace * 0.3, 0.35),
      (sidePosition, 0.25, 0),
    ]
    paths.append(GuideStroke(
      step: .jaw,
      points: jaw.map { projection.project(x: $0.0, y: $0.1, z: $0.2) }
    ))
    strokes = paths
    labels = [
      GuideLabel(text: "Hairline", point: projection.project(x: 0, y: -forehead, z: hairRadius)),
      GuideLabel(text: "Brow", point: projection.project(x: 0, y: 0, z: 1)),
      GuideLabel(text: "Nose base", point: projection.project(x: 0, y: nose, z: 0.95)),
      GuideLabel(text: "Chin", point: projection.project(x: 0, y: chin, z: 0.8)),
    ]
  }

  internal func strokes(through step: LoomisStep) -> [GuideStroke] {
    strokes.filter { $0.step.rawValue <= step.rawValue }
  }

  private static func faceLine(
    y: Double, width: Double, depth: Double, projection: Projection
  ) -> [GuidePoint] {
    (-20...20).map { index in
      let fraction = Double(index) / 20
      // These construction levels lie on the front plane and rotate with the head.
      return projection.project(
        x: width * fraction, y: y, z: depth
      )
    }
  }

  private static func bounded(
    _ value: Double, range: ClosedRange<Double>, fallback: Double
  ) -> Double {
    value.isFinite ? min(max(value, range.lowerBound), range.upperBound) : fallback
  }

  private struct Projection {
    internal let yaw: Double
    private let pitch: Double
    private let roll: Double
    private let radius: Double
    private let center: PaperPoint
    private let paper: PaperSize

    internal init(alignment: LoomisAlignment, paper: PaperSize) {
      yaw = LoomisGeometry.bounded(alignment.yaw, range: -90...90, fallback: 0) * .pi / 180
      pitch = LoomisGeometry.bounded(alignment.pitch, range: -40...40, fallback: 0) * .pi / 180
      roll = LoomisGeometry.bounded(alignment.roll, range: -90...90, fallback: 0) * .pi / 180
      radius = LoomisGeometry.bounded(alignment.radius, range: 0.08...0.5, fallback: 0.27)
        * min(paper.width, paper.height)
      center = alignment.center
      self.paper = paper
    }

    internal func project(x: Double, y: Double, z: Double) -> GuidePoint {
      let horizontal = x * cos(yaw) + z * sin(yaw)
      let depth = -x * sin(yaw) + z * cos(yaw)
      return onPaper(x: horizontal, y: y * cos(pitch) - depth * sin(pitch))
    }

    internal func onPaper(x: Double, y: Double) -> GuidePoint {
      GuidePoint(
        x: center.x + (x * cos(roll) - y * sin(roll)) * radius / paper.width,
        y: center.y + (x * sin(roll) + y * cos(roll)) * radius / paper.height
      )
    }
  }
}
