import SwiftUI

internal struct LoomisStepCard: View {
  // MARK: - Dependencies
  internal let step: LoomisStep

  // MARK: - Body
  internal var body: some View {
    VStack(alignment: .leading, spacing: 16) {
      Text("Step \(step.number) of \(LoomisStep.allCases.count)")
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(.secondary)
        .accessibilityIdentifier("loomisProgress")
      Text(step.title)
        .font(.title2.weight(.semibold))
        .accessibilityIdentifier("loomisStepTitle")
      instruction("Look at the reference", text: step.observation, symbol: "eye")
      instruction("On your paper", text: step.paperAction, symbol: "pencil.tip")
      instruction("Before moving on", text: step.checkpoint, symbol: "checkmark.circle")
    }
    .fixedSize(horizontal: false, vertical: true)
  }

  // MARK: - Subviews
  @ViewBuilder private func instruction(
    _ title: String, text: String, symbol: String
  ) -> some View {
    VStack(alignment: .leading, spacing: 4) {
      Label(title, systemImage: symbol).font(.headline)
      Text(text).foregroundStyle(.secondary)
    }
  }
}

internal struct LoomisStepNavigation: View {
  // MARK: - Dependencies
  @Binding internal var step: LoomisStep

  // MARK: - Body
  internal var body: some View {
    HStack(spacing: 16) {
      Button {
        if let previous = step.previous { step = previous }
      } label: {
        Label("Previous", systemImage: "chevron.left").frame(minHeight: 44)
      }
      .disabled(step.previous == nil)
      .accessibilityIdentifier("loomisPrevious")
      Spacer()
      if let next = step.next {
        Button {
          step = next
        } label: {
          Text("Next step").frame(minHeight: 44)
        }
        .buttonStyle(.borderedProminent)
        .accessibilityIdentifier("loomisNext")
      } else {
        Label("Ready to measure", systemImage: "ruler")
          .font(.headline)
          .accessibilityIdentifier("loomisReady")
      }
    }
  }
}
