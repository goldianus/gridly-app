import SwiftUI

internal struct LoomisLessonView: View {
  // MARK: - State Properties
  @State private var step: LoomisStep = .sphere
  @State private var pose: LoomisPose = .front

  // MARK: - Environment
  @Environment(\.dismiss) private var dismiss

  // MARK: - Body
  internal var body: some View {
    NavigationStack {
      ScrollViewReader { proxy in
        ScrollView {
          VStack(alignment: .leading, spacing: 24) {
            lesson.id("lessonTop")
            DisclosureGroup("About the method") { introduction.padding(.top, 8) }
            sources
          }
          .padding()
          .frame(maxWidth: 640)
          .frame(maxWidth: .infinity)
        }
        .onChange(of: step) { proxy.scrollTo("lessonTop", anchor: .top) }
      }
      .background(Color(.systemGroupedBackground))
      .navigationTitle("Learn Loomis")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
      }
    }
  }

  // MARK: - Subviews
  @ViewBuilder private var introduction: some View {
    VStack(alignment: .leading, spacing: 8) {
      Text("A simple structure for drawing heads").font(.headline)
      Text("Start with a ball, find the face direction, then check the proportions. Use the same six steps for every portrait.")
      Text("For objects or landscapes, use Measure instead. Match the person in your photo; no template fits every face.")
        .font(.subheadline)
        .foregroundStyle(.secondary)
    }
  }

  @ViewBuilder private var lesson: some View {
    VStack(alignment: .leading, spacing: 20) {
      Text("Step \(step.number) of \(LoomisStep.allCases.count)")
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(.secondary)
        .accessibilityIdentifier("loomisProgress")
      Text(step.title)
        .font(.title2.weight(.semibold))
        .accessibilityIdentifier("loomisStepTitle")
      Picker("Example view", selection: $pose) {
        ForEach(LoomisPose.allCases) { pose in Text(pose.rawValue).tag(pose) }
      }
      .accessibilityIdentifier("loomisExamplePose")
      LoomisDiagram(step: step, pose: pose)
        .frame(maxWidth: 280)
        .frame(maxWidth: .infinity)
      LoomisStepCard(step: step, showsHeading: false)
      LoomisStepNavigation(step: $step)
      Text("After cropping a photo, select Loomis in the workspace to follow these steps on your own reference.")
        .font(.footnote)
        .foregroundStyle(.secondary)
    }
  }

  @ViewBuilder private var sources: some View {
    DisclosureGroup("Tutorial references") {
      VStack(alignment: .leading, spacing: 12) {
        source("Loomis Method — Fine Art Tutorials", url: "https://finearttutorials.com/guide/loomis-method/")
        source("Front face — pawan nath ARTS", url: "https://www.youtube.com/watch?v=qh5HCbsnOD0")
        source("Portrait practice — Sketch & Shade", url: "https://www.youtube.com/watch?v=GH3_NUbRpCY")
        Text("Original Gridly illustrations. Tutorial links open in your browser.")
          .font(.footnote)
          .foregroundStyle(.secondary)
      }
      .padding(.top, 8)
    }
  }

  @ViewBuilder private func source(_ title: String, url: String) -> some View {
    if let destination = URL(string: url) {
      Link(destination: destination) {
        Label(title, systemImage: "arrow.up.right.square").frame(minHeight: 44)
      }
    }
  }
}
