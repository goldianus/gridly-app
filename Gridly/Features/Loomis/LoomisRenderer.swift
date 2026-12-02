import UIKit

/// One renderer for the lesson illustrations and the imported-photo overlay.
@MainActor
internal enum LoomisRenderer {
  internal static func draw(
    _ geometry: LoomisGeometry, through step: LoomisStep,
    in context: CGContext, size: CGSize,
    isPhoto: Bool, isDark: Bool = false, showsLabels: Bool = true
  ) {
    context.saveGState()
    defer { context.restoreGState() }
    context.clip(to: CGRect(origin: .zero, size: size))
    context.setLineCap(.round)
    context.setLineJoin(.round)
    let traits = UITraitCollection(userInterfaceStyle: isDark ? .dark : .light)
    for stroke in geometry.strokes(through: step) {
      guard let first = stroke.points.first else { continue }
      let path = CGMutablePath()
      path.move(to: location(first, size: size))
      for point in stroke.points.dropFirst() {
        path.addLine(to: location(point, size: size))
      }
      if stroke.isClosed { path.closeSubpath() }
      if isPhoto {
        context.addPath(path)
        context.setStrokeColor(UIColor.white.cgColor)
        context.setLineWidth(4.5)
        context.strokePath()
      }
      let isHighlighted = step == .check || stroke.step == step
      let color = isHighlighted
        ? UIColor.systemBlue
        : (isPhoto ? UIColor.black : UIColor.secondaryLabel.resolvedColor(with: traits))
      context.addPath(path)
      context.setStrokeColor(color.cgColor)
      context.setLineWidth(isHighlighted ? 2.5 : 1.25)
      context.strokePath()
    }
    if showsLabels && step.rawValue >= LoomisStep.thirds.rawValue {
      drawLabels(geometry.labels, in: context, size: size, traits: traits, isPhoto: isPhoto)
    }
  }

  private static func location(_ point: GuidePoint, size: CGSize) -> CGPoint {
    CGPoint(x: point.x * size.width, y: point.y * size.height)
  }

  private static func drawLabels(
    _ labels: [GuideLabel], in context: CGContext, size: CGSize,
    traits: UITraitCollection, isPhoto: Bool
  ) {
    UIGraphicsPushContext(context)
    defer { UIGraphicsPopContext() }
    let background = isPhoto ? UIColor.white : UIColor.secondarySystemBackground
      .resolvedColor(with: traits)
    let foreground = isPhoto ? UIColor.black : UIColor.label.resolvedColor(with: traits)
    let attributes: [NSAttributedString.Key: Any] = [
      .font: UIFont.systemFont(ofSize: 11, weight: .medium),
      .foregroundColor: foreground,
    ]
    for label in labels {
      let point = location(label.point, size: size)
      guard CGRect(origin: .zero, size: size).contains(point) else { continue }
      let text = label.text as NSString
      let textSize = text.size(withAttributes: attributes)
      let origin = CGPoint(
        x: max(0, min(point.x + 6, size.width - textSize.width - 8)),
        y: max(0, min(point.y + 3, size.height - textSize.height - 4))
      )
      background.setFill()
      UIBezierPath(roundedRect: CGRect(
        origin: origin, size: CGSize(width: textSize.width + 8, height: textSize.height + 4)
      ), cornerRadius: 3).fill()
      text.draw(at: CGPoint(x: origin.x + 4, y: origin.y + 2), withAttributes: attributes)
    }
  }
}
