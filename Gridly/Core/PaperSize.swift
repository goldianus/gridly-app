import Foundation

internal struct PaperSize: Equatable, Sendable {
  internal let width: Double
  internal let height: Double

  internal static let dimensionRange = 10.0...2000.0
  internal static let a4 = PaperSize(uncheckedWidth: 210, height: 297)

  internal var aspectRatio: Double { width / height }
  internal var label: String { "\(width.formatted()) × \(height.formatted()) mm" }

  internal init?(width: Double, height: Double) {
    guard Self.dimensionRange.contains(width), Self.dimensionRange.contains(height) else {
      return nil
    }
    self.width = width
    self.height = height
  }

  private init(uncheckedWidth width: Double, height: Double) {
    self.width = width
    self.height = height
  }

  internal func rotated() -> Self {
    Self(uncheckedWidth: height, height: width)
  }
}

internal enum PaperPreset: String, CaseIterable, Identifiable {
  case a5 = "A5"
  case a4 = "A4"
  case a3 = "A3"
  case a2 = "A2"
  case custom = "Custom"

  internal var id: Self { self }

  internal var dimensions: (width: Double, height: Double) {
    switch self {
    case .a5: (148, 210)
    case .a4, .custom: (210, 297)
    case .a3: (297, 420)
    case .a2: (420, 594)
    }
  }
}
