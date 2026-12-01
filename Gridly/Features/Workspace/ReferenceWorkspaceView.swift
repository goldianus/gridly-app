import SwiftUI

internal struct ReferenceWorkspaceView: View {
  // MARK: - State Properties
  @State private var model: WorkspaceModel
  @State private var isCropPresented = false

  // MARK: - Environment
  @Environment(\.dynamicTypeSize) private var dynamicTypeSize

  // MARK: - Initializer
  internal init(session: ReferenceSession) {
    _model = State(initialValue: WorkspaceModel(session: session))
  }

  // MARK: - Body
  internal var body: some View {
    GeometryReader { geometry in
      if geometry.size.width >= 760 && !dynamicTypeSize.isAccessibilitySize {
        HStack(spacing: 0) {
          canvas
          Divider()
          ScrollView {
            MeasurementControlsView(model: model)
          }
          .frame(width: 340)
        }
      } else {
        ScrollView {
          VStack(spacing: 0) {
            canvas.frame(height: max(220, geometry.size.height * 0.53))
            MeasurementControlsView(model: model)
          }
        }
      }
    }
    .navigationTitle("Measure")
    .navigationBarTitleDisplayMode(.inline)
    .toolbar {
      ToolbarItem(placement: .primaryAction) {
        Button("Crop", systemImage: "crop") { isCropPresented = true }
      }
    }
    .sheet(isPresented: $isCropPresented) {
      ReferenceCropView(
        image: model.session.image, paper: model.session.paper,
        adjustment: model.session.adjustment
      ) { model.applyCrop($0) }
    }
  }

  // MARK: - Subviews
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
      Text("Pinch to zoom · Drag to pan · Tap to place")
        .font(.caption)
        .foregroundStyle(.secondary)
        .padding(8)
    }
  }
}
