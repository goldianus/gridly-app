import SwiftUI

internal struct ReferenceWorkspaceView: View {
  // MARK: - Dependencies
  internal let session: ReferenceSession

  // MARK: - Body
  internal var body: some View {
    ScrollView {
      VStack(spacing: 16) {
        Text(session.paper.label).font(.headline)
        if let crop = session.crop {
          ReferenceImageView(image: session.image, crop: crop)
            .aspectRatio(session.paper.aspectRatio, contentMode: .fit)
        }
      }
      .padding()
      .frame(maxWidth: 680)
      .frame(maxWidth: .infinity)
    }
    .navigationTitle("Reference")
    .navigationBarTitleDisplayMode(.inline)
  }
}
