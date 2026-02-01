import SwiftUI

struct HtmlTableContainer<Content: View>: View {
    var style: BorderStyle = .outset
    var borderWidth: CGFloat = 3
    var content: Content
    
    init(style: BorderStyle = .outset, borderWidth: CGFloat = 3, @ViewBuilder content: () -> Content) {
        self.style = style
        self.borderWidth = borderWidth
        self.content = content()
    }
    
    var body: some View {
        content
            .padding(8)
            .background(RetroTheme.panel)
            .overlay(
                Rectangle()
                    .stroke(RetroTheme.border, lineWidth: 1)
            )
    }
}

struct HtmlTableContainer_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 20) {
            HtmlTableContainer(style: .outset) {
                Text("Outset Table")
                    .padding()
            }
            
            HtmlTableContainer(style: .inset) {
                Text("Inset Table")
                    .padding()
            }
        }
        .padding()
        .background(Color(white: 0.7))
    }
}
