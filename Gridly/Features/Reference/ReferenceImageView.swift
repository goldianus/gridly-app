import SwiftUI

/// The crop is shared with the measuring surface so preview and measurement use one mapping.
internal struct ReferenceImageView: View {
  // MARK: - Dependencies
  internal let image: UIImage
  internal let crop: ReferenceCrop

  // MARK: - Body
  internal var body: some View {
    GeometryReader { geometry in
      Image(uiImage: image)
        .resizable()
        .frame(
          width: geometry.size.width / crop.width,
          height: geometry.size.height / crop.height
        )
        .offset(
          x: -crop.x * geometry.size.width / crop.width,
          y: -crop.y * geometry.size.height / crop.height
        )
    }
    .clipped()
    .accessibilityLabel("Cropped reference photo")
  }
}
