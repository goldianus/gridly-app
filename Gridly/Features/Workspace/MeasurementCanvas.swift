import SwiftUI

internal struct MeasurementCanvas: UIViewRepresentable {
  // MARK: - Dependencies
  internal let model: WorkspaceModel

  // MARK: - Body
  internal func makeUIView(context: Context) -> PaperScrollView {
    PaperScrollView()
  }

  internal func updateUIView(_ view: PaperScrollView, context: Context) {
    view.configure(
      session: model.session,
      grid: model.mode == .loomis ? model.loomisGrid : model.grid,
      opacity: model.opacity,
      start: model.mode == .measure ? model.start : nil,
      end: model.mode == .measure ? model.end : nil,
      revision: model.viewportRevision,
      alignment: model.isGuideVisible ? model.alignment : nil,
      guideStep: model.loomisStep, guideOpacity: model.guideOpacity,
      isAligning: model.mode == .loomis,
      onTap: { model.handleCanvasTap($0) }
    )
  }
}

/// UIKit owns zoom/pan physics; point coordinates are read in untransformed paper bounds.
internal final class PaperScrollView: UIScrollView, UIScrollViewDelegate {
  private let paperView = PaperDrawingView()
  private var onTap: ((PaperPoint) -> Void)?
  private var lastViewportSize = CGSize.zero
  private var revision = -1
  private var aspectRatio = PaperSize.a4.aspectRatio

  internal override init(frame: CGRect) {
    super.init(frame: frame)
    delegate = self
    minimumZoomScale = 1
    maximumZoomScale = 6
    bouncesZoom = true
    contentInsetAdjustmentBehavior = .never
    backgroundColor = .secondarySystemBackground
    showsHorizontalScrollIndicator = false
    showsVerticalScrollIndicator = false
    addSubview(paperView)
    let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
    addGestureRecognizer(tap)
    paperView.isAccessibilityElement = true
    paperView.accessibilityIdentifier = "measurementCanvas"
    paperView.accessibilityLabel = "Reference canvas"
    paperView.accessibilityHint =
      "Pinch to zoom. Use point controls to place and adjust points without tapping the photo."
  }

  internal required init?(coder: NSCoder) {
    return nil
  }

  internal func configure(
    session: ReferenceSession, grid: GridStyle, opacity: Double,
    start: PaperPoint?, end: PaperPoint?, revision: Int,
    alignment: LoomisAlignment?, guideStep: LoomisStep, guideOpacity: Double,
    isAligning: Bool,
    onTap: @escaping (PaperPoint) -> Void
  ) {
    self.onTap = onTap
    aspectRatio = session.paper.aspectRatio
    paperView.session = session
    paperView.grid = grid
    paperView.photoOpacity = opacity
    paperView.start = start
    paperView.end = end
    paperView.alignment = alignment
    paperView.guideStep = guideStep
    paperView.guideOpacity = guideOpacity
    paperView.accessibilityValue = "\(session.paper.label), grid \(grid.rawValue)"
      + (alignment != nil ? ", Loomis step \(guideStep.number)" : "")
    paperView.accessibilityHint = isAligning
      ? "Tap to position the skull centre. Pinch to zoom. Alignment sliders are also available."
      : "Pinch to zoom. Use point controls to place and adjust points."
    paperView.setNeedsDisplay()
    if self.revision != revision {
      self.revision = revision
      lastViewportSize = .zero
      setNeedsLayout()
    }
  }

  internal override func layoutSubviews() {
    super.layoutSubviews()
    guard bounds.width > 0, bounds.height > 0 else { return }
    if bounds.size != lastViewportSize {
      lastViewportSize = bounds.size
      setZoomScale(1, animated: false)
      let inset = 24.0
      let availableWidth = max(bounds.width - inset, 1)
      let availableHeight = max(bounds.height - inset, 1)
      let width = min(availableWidth, availableHeight * aspectRatio)
      paperView.frame = CGRect(x: 0, y: 0, width: width, height: width / aspectRatio)
      contentSize = paperView.bounds.size
      centerPaper()
      contentOffset = CGPoint(x: -contentInset.left, y: -contentInset.top)
      paperView.setNeedsDisplay()
    }
  }

  internal func viewForZooming(in scrollView: UIScrollView) -> UIView? {
    paperView
  }

  internal func scrollViewDidZoom(_ scrollView: UIScrollView) {
    centerPaper()
  }

  internal func scrollViewDidEndZooming(
    _ scrollView: UIScrollView, with view: UIView?, atScale scale: CGFloat
  ) {
    // Redraw for precision after zooming, with a bounded backing store.
    let longestSide = max(paperView.bounds.width, paperView.bounds.height, 1)
    paperView.contentScaleFactor = min(
      (window?.screen.scale ?? 2) * scale, 2400 / longestSide
    )
    paperView.setNeedsDisplay()
  }

  private func centerPaper() {
    let horizontal = max((bounds.width - paperView.frame.width) / 2, 0)
    let vertical = max((bounds.height - paperView.frame.height) / 2, 0)
    contentInset = UIEdgeInsets(
      top: vertical, left: horizontal, bottom: vertical, right: horizontal
    )
  }

  @objc private func handleTap(_ gesture: UITapGestureRecognizer) {
    let location = gesture.location(in: paperView)
    guard paperView.bounds.contains(location) else { return }
    onTap?(PaperPoint(
      x: location.x / paperView.bounds.width,
      y: location.y / paperView.bounds.height
    ))
  }
}

private final class PaperDrawingView: UIView {
  internal var session: ReferenceSession?
  internal var grid: GridStyle = .thirds
  internal var photoOpacity = 1.0
  internal var start: PaperPoint?
  internal var end: PaperPoint?
  internal var alignment: LoomisAlignment?
  internal var guideStep: LoomisStep = .sphere
  internal var guideOpacity = 0.85

  internal override func draw(_ rect: CGRect) {
    guard let context = UIGraphicsGetCurrentContext(),
          let session, let crop = session.crop else { return }
    UIColor.white.setFill()
    context.fill(bounds)
    context.saveGState()
    context.setAlpha(photoOpacity)
    session.image.draw(in: CGRect(
      x: -crop.x * bounds.width / crop.width,
      y: -crop.y * bounds.height / crop.height,
      width: bounds.width / crop.width,
      height: bounds.height / crop.height
    ))
    context.restoreGState()
    drawGrid(in: context)
    if let alignment {
      context.saveGState()
      context.setAlpha(guideOpacity)
      LoomisRenderer.draw(
        LoomisGeometry(alignment: alignment, paper: session.paper),
        through: guideStep, in: context, size: bounds.size,
        isPhoto: true, showsLabels: false
      )
      context.restoreGState()
    }
    if let start, let end {
      let path = UIBezierPath()
      path.move(to: location(of: start))
      path.addLine(to: location(of: end))
      stroke(path, outer: 5, inner: 2, color: .systemBlue)
    }
    if let start { drawMarker(start, name: "A") }
    if let end { drawMarker(end, name: "B") }
  }

  private func drawGrid(in context: CGContext) {
    guard grid.divisions > 1 else { return }
    let path = UIBezierPath()
    for index in 1..<grid.divisions {
      let fraction = Double(index) / Double(grid.divisions)
      path.move(to: CGPoint(x: bounds.width * fraction, y: 0))
      path.addLine(to: CGPoint(x: bounds.width * fraction, y: bounds.height))
      path.move(to: CGPoint(x: 0, y: bounds.height * fraction))
      path.addLine(to: CGPoint(x: bounds.width, y: bounds.height * fraction))
    }
    context.saveGState()
    context.setAlpha(0.7)
    stroke(path, outer: 2, inner: 0.75, color: .black)
    context.restoreGState()
  }

  private func drawMarker(_ point: PaperPoint, name: String) {
    let location = location(of: point)
    let circle = UIBezierPath(
      ovalIn: CGRect(x: location.x - 6, y: location.y - 6, width: 12, height: 12)
    )
    UIColor.systemBlue.setFill()
    circle.fill()
    UIColor.white.setStroke()
    circle.lineWidth = 2
    circle.stroke()
    let labelRect = CGRect(
      x: min(max(location.x + 10, 0), bounds.width - 22),
      y: min(max(location.y - 30, 0), bounds.height - 24),
      width: 22, height: 24
    )
    UIColor.white.setFill()
    UIBezierPath(roundedRect: labelRect, cornerRadius: 4).fill()
    (name as NSString).draw(
      at: CGPoint(x: labelRect.minX + 5, y: labelRect.minY + 3),
      withAttributes: [
        .font: UIFont.systemFont(ofSize: 15, weight: .bold),
        .foregroundColor: UIColor.black,
      ]
    )
  }

  private func location(of point: PaperPoint) -> CGPoint {
    CGPoint(x: point.x * bounds.width, y: point.y * bounds.height)
  }

  private func stroke(_ path: UIBezierPath, outer: Double, inner: Double, color: UIColor) {
    UIColor.white.setStroke()
    path.lineWidth = outer
    path.stroke()
    color.setStroke()
    path.lineWidth = inner
    path.stroke()
  }
}
