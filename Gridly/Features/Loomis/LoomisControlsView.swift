import SwiftUI

internal struct LoomisControlsView: View {
  // MARK: - Dependencies
  @Bindable internal var model: WorkspaceModel

  // MARK: - State Properties
  @State private var isResetPresented = false

  // MARK: - Body
  internal var body: some View {
    VStack(alignment: .leading, spacing: 20) {
      stepHeading
      photoInstructions
      adjustments
      instructions
      displayControls
    }
    .padding()
    .confirmationDialog("Reset guide alignment?", isPresented: $isResetPresented) {
      Button("Reset alignment", role: .destructive) { model.resetAlignment() }
    } message: {
      Text("This restores the guide's position, angles and proportions. Your current step and measurements are kept.")
    }
  }

  // MARK: - Subviews
  @ViewBuilder private var stepHeading: some View {
    VStack(alignment: .leading, spacing: 8) {
      Text("Step \(model.loomisStep.number) of \(LoomisStep.allCases.count)")
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(.secondary)
        .accessibilityIdentifier("workspaceLoomisProgress")
      Text(model.loomisStep.title)
        .font(.title2.weight(.semibold))
        .accessibilityIdentifier("workspaceLoomisTitle")
      if model.loomisStep == .sphere {
        Text("Manual guide for human heads. Match the skull beneath the hair; the app does not detect a face.")
          .font(.footnote)
          .foregroundStyle(.secondary)
      }
    }
  }

  @ViewBuilder private var photoInstructions: some View {
    VStack(alignment: .leading, spacing: 8) {
      Label("1 · Find on your photo", systemImage: "eye")
        .font(.headline)
      Text(model.loomisStep.photoLandmark)
        .accessibilityIdentifier("workspaceLoomisLandmark")
      Text(model.loomisStep.observation)
        .font(.subheadline)
        .foregroundStyle(.secondary)
    }
  }

  @ViewBuilder private var adjustments: some View {
    VStack(alignment: .leading, spacing: 12) {
      Label("2 · Match the blue guide", systemImage: "scope")
        .font(.headline)
      Text(model.loomisStep.adjustmentHint)
        .font(.subheadline)
        .foregroundStyle(.secondary)
      switch model.loomisStep {
      case .sphere:
        alignmentPosition
      case .sidePlane:
        facingControls
      case .axes:
        angleControls
      case .thirds:
        thirdsControls
      case .jaw:
        adjustmentSlider("Jaw width", value: $model.alignment.jawWidth, range: 0.35...0.85)
      case .check:
        Button {
          model.mode = .measure
        } label: {
          Label("Measure the landmarks", systemImage: "ruler")
            .frame(minHeight: 44)
        }
        .buttonStyle(.borderedProminent)
        .accessibilityIdentifier("measureLoomisLandmarks")
        Text("The guide stays visible. Tap two real landmarks on the photo to compare their distance on paper.")
          .font(.subheadline)
          .foregroundStyle(.secondary)
      }
    }
  }

  @ViewBuilder private var alignmentPosition: some View {
    adjustmentSlider("Circle size", value: $model.alignment.radius, range: 0.08...0.5)
    adjustmentSlider("Horizontal centre", value: centerBinding(isHorizontal: true), range: 0...1)
    adjustmentSlider("Vertical centre", value: centerBinding(isHorizontal: false), range: 0...1)
  }

  @ViewBuilder private var facingControls: some View {
    Menu("Choose facing direction") {
      ForEach(LoomisPose.allCases) { pose in
        Button(pose.rawValue) { model.alignment.yaw = pose.yaw }
      }
    }
    .frame(minHeight: 44)
    .accessibilityIdentifier("loomisFacing")
    adjustmentSlider("Turn left / right", value: $model.alignment.yaw, range: -90...90, unit: "°")
    Text("Left and right describe where the face points in the photo.")
      .font(.footnote)
      .foregroundStyle(.secondary)
  }

  @ViewBuilder private var angleControls: some View {
    adjustmentSlider("Head tilt", value: $model.alignment.roll, range: -90...90, unit: "°")
    adjustmentSlider("Look down / up", value: $model.alignment.pitch, range: -40...40, unit: "°")
    Text("The brow line crosses the middle of the cranial ball. It is not the eye line.")
      .font(.footnote)
      .foregroundStyle(.secondary)
  }

  @ViewBuilder private var thirdsControls: some View {
    adjustmentSlider("Hairline to brow", value: $model.alignment.forehead, range: 0.35...0.95)
    adjustmentSlider("Brow to nose", value: $model.alignment.nose, range: 0.35...0.95)
    adjustmentSlider("Nose to chin", value: $model.alignment.lowerFace, range: 0.35...0.95)
    Text("Start with roughly equal thirds, then match the person. Foreshortening can make the visible intervals unequal.")
      .font(.footnote)
      .foregroundStyle(.secondary)
  }

  @ViewBuilder private var instructions: some View {
    VStack(alignment: .leading, spacing: 12) {
      Label("3 · Draw on your paper", systemImage: "pencil.tip")
        .font(.headline)
      Text(model.loomisStep.paperAction).foregroundStyle(.secondary)
      Label("4 · Before the next step", systemImage: "checkmark.circle")
        .font(.headline)
      Text(model.loomisStep.checkpoint)
        .accessibilityIdentifier("workspaceLoomisCheckpoint")
      DisclosureGroup("Illustrated example") {
        VStack(alignment: .leading, spacing: 12) {
          LoomisDiagram(step: model.loomisStep, pose: examplePose)
            .frame(maxWidth: 240)
            .frame(maxWidth: .infinity)
          Text(model.loomisStep.observation).foregroundStyle(.secondary)
          Text("Example proportions. Adjust the guide on your photo to match your subject.")
            .font(.footnote)
            .foregroundStyle(.secondary)
        }
        .padding(.top, 8)
      }
    }
  }

  @ViewBuilder private var displayControls: some View {
    DisclosureGroup("Guide and reference settings") {
      VStack(alignment: .leading, spacing: 12) {
        Toggle("Show Loomis overlay", isOn: $model.isGuideVisible)
        adjustmentSlider("Guide opacity", value: $model.guideOpacity, range: 0.2...1)
        adjustmentSlider("Photo opacity", value: $model.opacity, range: 0...1)
        Picker("Grid", selection: $model.loomisGrid) {
          ForEach(GridStyle.allCases) { grid in Text(grid.rawValue).tag(grid) }
        }
        .pickerStyle(.segmented)
        Button("Reset alignment", role: .destructive) { isResetPresented = true }
          .frame(minHeight: 44)
        Button("Return to step 1") { model.loomisStep = .sphere }
          .frame(minHeight: 44)
      }
      .padding(.top, 8)
    }
  }

  @ViewBuilder private func adjustmentSlider(
    _ title: String, value: Binding<Double>, range: ClosedRange<Double>, unit: String? = nil
  ) -> some View {
    VStack(alignment: .leading, spacing: 4) {
      HStack {
        Text(title).font(.subheadline)
        if let unit {
          Spacer()
          Text("\(Int(value.wrappedValue))\(unit)")
            .font(.subheadline.monospacedDigit())
            .foregroundStyle(.secondary)
        }
      }
      Slider(value: value, in: range) { Text(title) }
    }
  }

  // MARK: - Helpers
  private var examplePose: LoomisPose {
    LoomisPose.allCases.min {
      abs($0.yaw - model.alignment.yaw) < abs($1.yaw - model.alignment.yaw)
    } ?? .front
  }

  private func centerBinding(isHorizontal: Bool) -> Binding<Double> {
    Binding(
      get: { isHorizontal ? model.alignment.center.x : model.alignment.center.y },
      set: { value in
        model.alignment.center = PaperPoint(
          x: isHorizontal ? value : model.alignment.center.x,
          y: isHorizontal ? model.alignment.center.y : value
        )
      }
    )
  }
}
