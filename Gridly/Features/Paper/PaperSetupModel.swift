import PhotosUI
import SwiftUI

@MainActor
@Observable
internal final class PaperSetupModel {
  internal enum ImportState {
    case idle
    case loading
    case loaded(UIImage)
    case failed(String)
  }

  internal var preset: PaperPreset = .a4
  internal var isLandscape = false
  internal var customWidth = "210"
  internal var customHeight = "297"
  internal private(set) var importState: ImportState = .idle
  private let loader: any PhotoLoading
  private var importRevision = 0

  internal init(loader: any PhotoLoading) {
    self.loader = loader
  }

  internal var paper: PaperSize? {
    let dimensions = preset.dimensions
    let width = preset == .custom ? Self.parse(customWidth) : dimensions.width
    let height = preset == .custom ? Self.parse(customHeight) : dimensions.height
    guard let width, let height, let size = PaperSize(width: width, height: height) else {
      return nil
    }
    return isLandscape ? size.rotated() : size
  }

  internal var isLoading: Bool {
    if case .loading = importState { return true }
    return false
  }

  internal var importedImage: UIImage? {
    if case .loaded(let image) = importState { return image }
    return nil
  }

  internal func importPhoto(_ item: PhotosPickerItem) async {
    importRevision += 1
    let revision = importRevision
    importState = .loading
    do {
      let image = try await loader.load(item)
      try Task.checkCancellation()
      guard revision == importRevision else { return }
      importState = .loaded(image)
    } catch is CancellationError {
      if revision == importRevision { importState = .idle }
    } catch {
      guard revision == importRevision else { return }
      if Task.isCancelled {
        importState = .idle
        return
      }
      importState = .failed(error.localizedDescription)
    }
  }

  internal func clearImport() {
    importRevision += 1
    importState = .idle
  }

  private static func parse(_ text: String) -> Double? {
    Double(text.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: "."))
  }
}
