import SwiftUI

internal struct MeasurementControlsView: View {
  // MARK: - Dependencies
  @Bindable internal var model: WorkspaceModel

  // MARK: - State Properties
  @State private var hasCopied = false

  // MARK: - Body
  internal var body: some View {
    VStack(alignment: .leading, spacing: 20) {
      measurementResult
      pointControls
      Divider()
      referenceControls
    }
    .padding()
    .onChange(of: model.measurement) { hasCopied = false }
  }

  // MARK: - Subviews
  @ViewBuilder private var measurementResult: some View {
    VStack(alignment: .leading, spacing: 12) {
      if let result = model.measurement {
        Text("\(Measurement.format(result.distanceMillimetres)) mm")
          .font(.largeTitle.weight(.semibold))
          .monospacedDigit()
          .textSelection(.enabled)
          .accessibilityIdentifier("measurementDistance")
        Text("Distance on your paper").foregroundStyle(.secondary)
        LabeledContent(
          "Horizontal",
          value: "\(Measurement.format(result.horizontalMillimetres)) mm · \(percent(result.horizontalFraction)) of width"
        )
        LabeledContent(
          "Vertical",
          value: "\(Measurement.format(result.verticalMillimetres)) mm · \(percent(result.verticalFraction)) of height"
        )
        LabeledContent("Distance / paper width", value: percent(result.distanceToWidthRatio))
        Button(hasCopied ? "Copied" : "Copy measurement", systemImage: hasCopied ? "checkmark" : "doc.on.doc") {
          UIPasteboard.general.string = result.summary
          hasCopied = true
        }
        .buttonStyle(.borderedProminent)
        .controlSize(.large)
        .accessibilityIdentifier("copyMeasurement")
      } else {
        Label("Measure your reference", systemImage: "ruler")
          .font(.headline)
        Text("Place two points to find the distance in millimetres on your paper.")
          .foregroundStyle(.secondary)
      }
    }
    .font(.subheadline)
    .monospacedDigit()
  }

  @ViewBuilder private var pointControls: some View {
    VStack(alignment: .leading, spacing: 12) {
      Picker("Active point", selection: $model.selectedEndpoint) {
        ForEach(WorkspaceModel.Endpoint.allCases) { endpoint in
          Text("Point \(endpoint.rawValue)").tag(endpoint)
        }
      }
      .pickerStyle(.segmented)
      Text(model.instruction).font(.subheadline)
      if model.selectedPoint != nil {
        Text("Fine adjustment · \(Measurement.format(0.1)) mm per tap")
          .font(.caption)
          .foregroundStyle(.secondary)
        HStack(spacing: 8) {
          nudgeButton("Move left", symbol: "arrow.left", horizontal: -0.1, vertical: 0)
          nudgeButton("Move right", symbol: "arrow.right", horizontal: 0.1, vertical: 0)
          nudgeButton("Move up", symbol: "arrow.up", horizontal: 0, vertical: -0.1)
          nudgeButton("Move down", symbol: "arrow.down", horizontal: 0, vertical: 0.1)
        }
      } else {
        Button {
          model.placePoint(PaperPoint(x: 0.5, y: 0.5))
        } label: {
          Text("Place point \(model.selectedEndpoint.rawValue) at center")
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .accessibilityIdentifier("placePointAtCenter")
      }
      Button {
        model.clearMeasurement()
      } label: {
        Label("Clear measurement", systemImage: "arrow.counterclockwise")
          .frame(minHeight: 44)
          .contentShape(Rectangle())
      }
      .disabled(model.start == nil && model.end == nil)
      .accessibilityIdentifier("clearMeasurement")
    }
  }

  @ViewBuilder private var referenceControls: some View {
    VStack(alignment: .leading, spacing: 12) {
      Text("Reference").font(.headline)
      if model.hasStartedLoomis {
        Toggle("Show Loomis overlay", isOn: $model.isGuideVisible)
        Text("Measure the actual landmarks in the photo, not just the guide lines.")
          .font(.footnote)
          .foregroundStyle(.secondary)
      }
      Picker("Grid", selection: $model.grid) {
        ForEach(GridStyle.allCases) { grid in Text(grid.rawValue).tag(grid) }
      }
      .pickerStyle(.segmented)
      Text("Photo opacity").font(.subheadline)
      Slider(value: $model.opacity, in: 0...1) { Text("Photo opacity") }
      Text("The cropped photo fills \(model.session.paper.label). Measurements are estimates; zoom in to place points carefully.")
        .font(.footnote)
        .foregroundStyle(.secondary)
    }
  }

  @ViewBuilder private func nudgeButton(
    _ title: String, symbol: String, horizontal: Double, vertical: Double
  ) -> some View {
    Button {
      model.nudge(horizontal: horizontal, vertical: vertical)
    } label: {
      Image(systemName: symbol)
        .frame(maxWidth: .infinity, minHeight: 44)
    }
    .buttonStyle(.bordered)
    .accessibilityLabel(title)
  }

  // MARK: - Helpers
  private func percent(_ value: Double) -> String {
    "\(Measurement.format(value * 100))%"
  }
}
