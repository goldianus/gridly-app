import SwiftUI

internal struct LoomisDiagram: View {
  // MARK: - Dependencies
  internal let step: LoomisStep
  internal var pose: LoomisPose = .front

  // MARK: - Environment
  @Environment(\.colorScheme) private var colorScheme

  // MARK: - Constants
  private static let paper = PaperSize(width: 250, height: 250) ?? .a4

  // MARK: - Body
  internal var body: some View {
    Canvas { context, size in
      var alignment = LoomisAlignment()
      alignment.center = PaperPoint(x: 0.46, y: 0.36)
      alignment.radius = 0.34
      alignment.yaw = pose.yaw
      let geometry = LoomisGeometry(alignment: alignment, paper: Self.paper)
      context.withCGContext { context in
        LoomisRenderer.draw(
          geometry, through: step, in: context, size: size,
          isPhoto: false, isDark: colorScheme == .dark
        )
      }
    }
    .aspectRatio(1, contentMode: .fit)
    .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    .accessibilityLabel("Loomis illustration: \(pose.rawValue), \(step.title). \(step.observation)")
    .accessibilityIdentifier("loomisDiagram")
  }
}
