import PhotosUI
import SwiftUI

internal struct ContentView: View {
  // MARK: - State Properties
  @State private var model = PaperSetupModel(loader: SystemPhotoLoader())
  @State private var selectedPhoto: PhotosPickerItem?
  @State private var session: ReferenceSession?
  @State private var isWorkspacePresented = false
  @FocusState private var isDimensionFocused: Bool

  // MARK: - Body
  internal var body: some View {
    NavigationStack {
      Form {
        introduction
        paperControls
        importControls
      }
      .navigationTitle("Gridly")
      .toolbar {
        ToolbarItemGroup(placement: .keyboard) {
          Spacer()
          Button("Done") { isDimensionFocused = false }
        }
      }
      .navigationDestination(isPresented: $isWorkspacePresented) {
        if let session { ReferenceWorkspaceView(session: session) }
      }
      .sheet(isPresented: cropPresentation, onDismiss: finishImport) {
        if let image = model.importedImage, let paper = model.paper {
          ReferenceCropView(image: image, paper: paper) { adjustment in
            session = ReferenceSession(image: image, paper: paper, adjustment: adjustment)
          }
        }
      }
      .task(id: selectedPhoto) {
        if let selectedPhoto {
          session = nil
          isDimensionFocused = false
          await model.importPhoto(selectedPhoto)
          if case .failed = model.importState { self.selectedPhoto = nil }
        }
      }
    }
  }

  // MARK: - Subviews
  @ViewBuilder private var introduction: some View {
    Section {
      Label("From photo to paper", systemImage: "ruler")
        .font(.title2.weight(.semibold))
      Text("Measure proportions in millimetres for your drawing. Start with your paper size.")
        .foregroundStyle(.secondary)
    }
  }

  @ViewBuilder private var paperControls: some View {
    @Bindable var model = model
    Section {
      Picker("Paper size", selection: $model.preset) {
        ForEach(PaperPreset.allCases) { preset in
          Text(preset.rawValue).tag(preset)
        }
      }
      .accessibilityIdentifier("paperPreset")
      if model.preset == .custom {
        dimensionField("Width (mm)", text: $model.customWidth, identifier: "customWidth")
        dimensionField("Height (mm)", text: $model.customHeight, identifier: "customHeight")
      }
      Toggle("Rotate paper", isOn: $model.isLandscape)
      if let paper = model.paper {
        LabeledContent("Final size", value: paper.label)
          .monospacedDigit()
      } else {
        Text("Enter a width and height between 10 and 2,000 mm.")
          .foregroundStyle(.red)
          .accessibilityIdentifier("paperValidation")
      }
    } header: {
      Text("Your paper")
    } footer: {
      Text("The photo will be cropped to this shape and will fill the entire paper.")
    }
    .disabled(model.isLoading)
  }

  @ViewBuilder private var importControls: some View {
    Section {
      PhotosPicker(selection: $selectedPhoto, matching: .images) {
        Label("Choose reference photo", systemImage: "photo.on.rectangle")
          .frame(maxWidth: .infinity, minHeight: 32)
      }
      .disabled(model.paper == nil || model.isLoading)
      .accessibilityIdentifier("choosePhoto")
      if model.isLoading {
        ProgressView("Opening photo…")
      }
      if case .failed(let message) = model.importState {
        Text(message).foregroundStyle(.red)
      }
    } footer: {
      Text("Photos stay on your device. This prototype does not save sessions.")
    }
  }

  @ViewBuilder private func dimensionField(
    _ title: String, text: Binding<String>, identifier: String
  ) -> some View {
    LabeledContent(title) {
      TextField(title, text: text)
        .keyboardType(.decimalPad)
        .focused($isDimensionFocused)
        .multilineTextAlignment(.trailing)
        .accessibilityIdentifier(identifier)
    }
  }

  // MARK: - Actions
  private var cropPresentation: Binding<Bool> {
    Binding(
      get: { model.importedImage != nil },
      set: { if !$0 { model.clearImport() } }
    )
  }

  private func finishImport() {
    selectedPhoto = nil
    model.clearImport()
    if session != nil { isWorkspacePresented = true }
  }
}

#Preview {
  ContentView()
}
