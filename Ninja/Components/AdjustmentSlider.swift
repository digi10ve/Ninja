import SwiftUI

/// A retro-styled slider that matches the app's blocky aesthetic.
struct AdjustmentSlider: View {
    let label: String
    @Binding var value: Float
    let color: Color
    var range: ClosedRange<Float> = 0...1
    
    @State private var isDragging = false
    
    // Retro metrics
    private let trackHeight: CGFloat = 6
    private let thumbWidth: CGFloat = 10
    private let thumbHeight: CGFloat = 18
    
    // Helper to normalize value to 0-1
    private func normalize(_ val: Float) -> CGFloat {
        let length = range.upperBound - range.lowerBound
        return CGFloat((val - range.lowerBound) / length)
    }
    
    // Helper to map 0-1 back to value range
    private func mapFromPercentage(_ pct: CGFloat) -> Float {
        let length = range.upperBound - range.lowerBound
        return range.lowerBound + Float(pct) * length
    }
    
    var body: some View {
        VStack(spacing: 6) {
            // Header: Just the label, centered to match the blocky buttons, or leading.
            // Keeping it simple and direct.
            Text(label)
                .font(.custom("Helvetica Neue", size: 10))
                .fontWeight(.medium)
                .foregroundColor(RetroTheme.text.opacity(0.8))
                .tracking(0.5)
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Container for touch
                    Rectangle()
                        .fill(Color.clear)
                        .contentShape(Rectangle())
                    
                    // Track Background (Inset look)
                    Rectangle()
                        .fill(RetroTheme.panel) // Base panel color
                        .border(RetroTheme.border, width: 1) // Outline
                        .frame(height: trackHeight)
                        .overlay(
                            // Inner shadow/depth effect (simplified)
                            Rectangle()
                                .fill(Color.black.opacity(0.1))
                                .padding(1)
                        )
                    
                    // Filled Track (The active part)
                    let fillWidth = normalize(value) * geometry.size.width
                    Rectangle()
                        .fill(color.opacity(0.8))
                        .frame(width: fillWidth, height: trackHeight - 2)
                        .offset(x: 1) // Inset slightly
                    
                    // 50% Reference Line
                    Rectangle()
                        .fill(RetroTheme.border.opacity(0.8))
                        .frame(width: 1, height: trackHeight + 2)
                        .offset(x: geometry.size.width * 0.5)
                    
                    // Thumb (Blocky switch)
                    Rectangle()
                        .fill(Color(white: 0.85)) // Light gray "plastic" look
                        .frame(width: thumbWidth, height: thumbHeight)
                        .overlay(
                            Rectangle()
                                .stroke(RetroTheme.border, lineWidth: 1)
                        )
                        .shadow(color: Color.black.opacity(0.2), radius: 0, x: 1, y: 1)
                        .opacity(isDragging ? 0.6 : 1.0) // Feedback: transparent when pressing
                        .animation(.easeInOut(duration: 0.1), value: isDragging)
                        .offset(x: normalize(value) * (geometry.size.width - thumbWidth))
                }
                .frame(height: thumbHeight)
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { action in
                            let width = geometry.size.width - thumbWidth
                            let dragX = action.location.x
                            
                            // Calculate percentage 0-1
                            let percentage = max(0, min(1, dragX / width))
                            
                            // Map back to value range
                            self.value = mapFromPercentage(percentage)
                            self.isDragging = true
                        }
                        .onEnded { _ in
                            self.isDragging = false
                        }
                )
            }
            .frame(height: thumbHeight)
        }
        .padding(.vertical, 4)
        // No horizontal padding here, let the container handle it to align with edges
    }
}

struct AdjustmentSlider_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            Color.white.edgesIgnoringSafeArea(.all)
            VStack(spacing: 20) {
                AdjustmentSlider(
                    label: "GLOW", 
                    value: .constant(0.5), 
                    color: .blue
                )
                AdjustmentSlider(
                    label: "TEMP (-1 to 1)", 
                    value: .constant(0.0), 
                    color: .orange,
                    range: -1...1
                )
            }
            .padding()
            .frame(width: 300)
            .background(Color(white: 0.95))
        }
    }
}
