import Foundation

internal struct PaperPoint: Equatable, Sendable {
  internal let x: Double
  internal let y: Double

  internal init(x: Double, y: Double) {
    self.x = x.isFinite ? min(max(x, 0), 1) : 0
    self.y = y.isFinite ? min(max(y, 0), 1) : 0
  }
}

internal struct Measurement: Equatable, Sendable {
  internal let start: PaperPoint
  internal let end: PaperPoint
  internal let paper: PaperSize

  internal var horizontalFraction: Double { abs(end.x - start.x) }
  internal var verticalFraction: Double { abs(end.y - start.y) }
  internal var horizontalMillimetres: Double { horizontalFraction * paper.width }
  internal var verticalMillimetres: Double { verticalFraction * paper.height }
  internal var distanceMillimetres: Double {
    hypot(horizontalMillimetres, verticalMillimetres)
  }
  internal var distanceToWidthRatio: Double { distanceMillimetres / paper.width }

  internal var summary: String {
    """
    Gridly · Paper \(paper.label)
    Distance: \(Self.format(distanceMillimetres)) mm
    Horizontal: \(Self.format(horizontalMillimetres)) mm (\(Self.format(horizontalFraction * 100))% of width)
    Vertical: \(Self.format(verticalMillimetres)) mm (\(Self.format(verticalFraction * 100))% of height)
    Distance / paper width: \(Self.format(distanceToWidthRatio * 100))%
    Measured on the cropped reference filling the paper.
    """
  }

  internal static func format(_ value: Double) -> String {
    value.formatted(.number.precision(.fractionLength(1)))
  }
}

internal enum GridStyle: String, CaseIterable, Identifiable {
  case none = "Off"
  case thirds = "Thirds"
  case eight = "8 × 8"

  internal var id: Self { self }
  internal var divisions: Int {
    switch self {
    case .none: 0
    case .thirds: 3
    case .eight: 8
    }
  }
}
