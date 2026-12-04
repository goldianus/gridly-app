import SwiftUI

internal struct ReferenceWorkspaceView: View {
  // MARK: - State Properties
  @State private var model: WorkspaceModel
  @State private var isCropPresented = false
  @State private var isLessonPresented = false

  // MARK: - Environment
  @Environment(\.dynamicTypeSize) private var dynamicTypeSize

  // MARK: - Initializer
  internal init(session: ReferenceSession) {
    _model = State(initialValue: WorkspaceModel(session: session))
  }

  // MARK: - Body
  internal var body: some View {
    VStack(spacing: 0) {
      modePicker
      workspace
    }
    .navigationTitle(model.mode == .loomis ? "Loomis guide" : "Measure")
    .navigationBarTitleDisplayMode(.inline)
    .toolbar {
      ToolbarItemGroup(placement: .primaryAction) {
        Button("Learn Loomis", systemImage: "book") { isLessonPresented = true }
        Button("Crop", systemImage: "crop") { isCropPresented = true }
      }
    }
    .sheet(isPresented: $isCropPresented) {
      ReferenceCropView(
        image: model.session.image, paper: model.session.paper,
        adjustment: model.session.adjustment
      ) { model.applyCrop($0) }
    }
    .sheet(isPresented: $isLessonPresented) { LoomisLessonView() }
  }

  // MARK: - Subviews
  @ViewBuilder private var modePicker: some View {
    @Bindable var model = model
    Picker("Workspace mode", selection: $model.mode) {
      ForEach(WorkspaceModel.Mode.allCases) { mode in Text(mode.rawValue).tag(mode) }
    }
    .pickerStyle(.segmented)
    .padding(.horizontal)
    .padding(.vertical, 8)
    .accessibilityIdentifier("workspaceMode")
  }

  @ViewBuilder private var workspace: some View {
    GeometryReader { geometry in
      if geometry.size.width >= 760 && !dynamicTypeSize.isAccessibilitySize {
        HStack(spacing: 0) {
          canvas
          Divider()
          controlsPanel.frame(width: 340)
        }
      } else if model.mode == .loomis && geometry.size.height >= 500
        && !dynamicTypeSize.isAccessibilitySize {
        VStack(spacing: 0) {
          canvas.frame(height: geometry.size.height * 0.45)
          Divider()
          controlsPanel
        }
      } else {
        ScrollViewReader { proxy in
          ScrollView {
            VStack(spacing: 0) {
              canvas
                .frame(height: max(220, geometry.size.height * 0.53))
                .id("workspaceTop")
              if model.mode == .loomis {
                LoomisControlsView(model: model)
                guideNavigation.padding()
              } else {
                MeasurementControlsView(model: model)
              }
            }
          }
          .onChange(of: model.loomisStep) { proxy.scrollTo("workspaceTop", anchor: .top) }
          .onChange(of: model.mode) { proxy.scrollTo("workspaceTop", anchor: .top) }
        }
      }
    }
  }

  @ViewBuilder private var controlsPanel: some View {
    if model.mode == .loomis {
      VStack(spacing: 0) {
        ScrollViewReader { proxy in
          ScrollView {
            LoomisControlsView(model: model).id("stepTop")
          }
          .accessibilityIdentifier("loomisControlsScroll")
          .onChange(of: model.loomisStep) { proxy.scrollTo("stepTop", anchor: .top) }
        }
        Divider()
        guideNavigation.padding(.horizontal).padding(.vertical, 8)
      }
    } else {
      ScrollView { MeasurementControlsView(model: model) }
    }
  }

  @ViewBuilder private var guideNavigation: some View {
    @Bindable var model = model
    LoomisStepNavigation(step: $model.loomisStep)
  }

  @ViewBuilder private var canvas: some View {
    VStack(spacing: 0) {
      HStack {
        Text(model.session.paper.label).font(.subheadline).monospacedDigit()
        Spacer()
        Button {
          model.fitToScreen()
        } label: {
          Label("Fit", systemImage: "arrow.down.right.and.arrow.up.left")
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .accessibilityLabel("Fit paper to screen")
      }
      .padding(.horizontal)
      .padding(.vertical, 8)
      MeasurementCanvas(model: model)
      Text(model.mode == .loomis
        ? "Blue: current construction · Tap to move the skull centre · Pinch to zoom"
        : "Pinch to zoom · Drag to pan · Tap to place")
        .font(.caption)
        .foregroundStyle(.secondary)
        .padding(8)
    }
  }
}
