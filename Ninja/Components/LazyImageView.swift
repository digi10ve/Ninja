import SwiftUI

/// Optimized image component that prevents flickering during updates.
struct LazyImageView: View {
    let image: UIImage?
    let contentMode: ContentMode
    
    @State private var displayImage: UIImage?
    
    init(_ image: UIImage?, contentMode: ContentMode = .fit) {
        self.image = image
        self.contentMode = contentMode
    }
    
    var body: some View {
        ZStack {
            if let displayImage = displayImage {
                Image(uiImage: displayImage)
                    .resizable()
                    .aspectRatio(contentMode: contentMode)
            } else if image != nil {
                // Initial loading state placeholder
                Rectangle()
                    .fill(Color.black.opacity(0.1))
                    .overlay(ProgressView().scaleEffect(0.8))
            }
        }
        .onAppear {
            displayImage = image
        }
        .onChange(of: image) { _, newImage in
            // Direct update without clearing to prevent flickering (gapless update)
            if let new = newImage {
                displayImage = new
            }
        }
    }
}
