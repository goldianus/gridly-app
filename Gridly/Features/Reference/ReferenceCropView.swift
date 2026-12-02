import SwiftUI

internal struct ReferenceCropView: View {
  // MARK: - Dependencies
  internal let image: UIImage
  internal let paper: PaperSize
  internal let onConfirm: (CropAdjustment) -> Void

  // MARK: - State Properties
  @State private var adjustment: CropAdjustment
  @State private var dragOrigin: CropAdjustment?

  // MARK: - Environment
  @Environment(\.dismiss) private var dismiss

  // MARK: - Initializer
  internal init(
    image: UIImage, paper: PaperSize,
    adjustment: CropAdjustment = CropAdjustment(),
    onConfirm: @escaping (CropAdjustment) -> Void
  ) {
    self.image = image
    self.paper = paper
    self.onConfirm = onConfirm
    _adjustment = State(initialValue: adjustment)
  }

  // MARK: - Body
  internal var body: some View {
    NavigationStack {
      GeometryReader { geometry in
        ScrollView {
          VStack(spacing: 24) {
            preview
              .frame(height: max(180, min(geometry.size.height * 0.55, 480)))
            controls
          }
          .padding()
          .frame(maxWidth: 680)
          .frame(maxWidth: .infinity)
        }
      }
      .background(Color(.systemGroupedBackground))
      .navigationTitle("Crop to paper")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar { toolbar }
    }
  }

  // MARK: - Subviews
  @ViewBuilder private var preview: some View {
    GeometryReader { geometry in
      let width = min(geometry.size.width, geometry.size.height * paper.aspectRatio)
      let height = width / paper.aspectRatio
      if let crop = adjustment.crop(image: image, paper: paper) {
        ReferenceImageView(image: image, crop: crop)
          .frame(width: width, height: height)
          .overlay(Rectangle().strokeBorder(.white.opacity(0.8), lineWidth: 1))
          .contentShape(Rectangle())
          .gesture(dragGesture(width: width, height: height, crop: crop))
          .frame(maxWidth: .infinity, maxHeight: .infinity)
      }
    }
    .accessibilityIdentifier("cropPreview")
  }

  @ViewBuilder private var controls: some View {
    VStack(alignment: .leading, spacing: 16) {
      Text(paper.label).font(.headline).monospacedDigit()
      Text("Drag the photo to compose your drawing. Only the area inside the paper is used.")
        .font(.subheadline)
        .foregroundStyle(.secondary)
      Text("For a portrait, keep the skull and chin in the crop. Next, choose Loomis for guided construction or Measure to check distances.")
        .font(.footnote)
        .foregroundStyle(.secondary)
      slider("Zoom", value: $adjustment.zoom, range: 1...4)
      slider("Horizontal position", value: $adjustment.horizontalPosition, range: 0...1)
        .disabled((adjustment.crop(image: image, paper: paper)?.width ?? 1) >= 1)
      slider("Vertical position", value: $adjustment.verticalPosition, range: 0...1)
        .disabled((adjustment.crop(image: image, paper: paper)?.height ?? 1) >= 1)
      Button {
        adjustment = CropAdjustment()
      } label: {
        Label("Reset crop", systemImage: "arrow.counterclockwise")
          .frame(minHeight: 44)
          .contentShape(Rectangle())
      }
    }
  }

  @ToolbarContentBuilder private var toolbar: some ToolbarContent {
    ToolbarItem(placement: .cancellationAction) {
      Button("Cancel") { dismiss() }
    }
    ToolbarItem(placement: .confirmationAction) {
      Button("Use crop") {
        onConfirm(adjustment)
        dismiss()
      }
      .fontWeight(.semibold)
      .accessibilityIdentifier("confirmCrop")
    }
  }

  @ViewBuilder private func slider(
    _ title: String, value: Binding<Double>, range: ClosedRange<Double>
  ) -> some View {
    VStack(alignment: .leading, spacing: 4) {
      Text(title).font(.subheadline)
      Slider(value: value, in: range) { Text(title) }
    }
  }

  // MARK: - Actions
  private func dragGesture(
    width: Double, height: Double, crop: ReferenceCrop
  ) -> some Gesture {
    DragGesture()
      .onChanged { value in
        if dragOrigin == nil { dragOrigin = adjustment }
        guard let origin = dragOrigin else { return }
        let overflowX = width / crop.width - width
        let overflowY = height / crop.height - height
        if overflowX > 0 {
          adjustment.horizontalPosition = min(max(
            origin.horizontalPosition - value.translation.width / overflowX, 0
          ), 1)
        }
        if overflowY > 0 {
          adjustment.verticalPosition = min(max(
            origin.verticalPosition - value.translation.height / overflowY, 0
          ), 1)
        }
      }
      .onEnded { _ in dragOrigin = nil }
  }
}
