import SwiftUI

struct RetroButton: View {
    var title: String
    var action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.custom("Helvetica Neue", size: 12))
                .fontWeight(.medium)
                .foregroundColor(RetroTheme.text)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity)
                .background(RetroTheme.panel)
                .overlay(
                    Rectangle()
                        .stroke(RetroTheme.border, lineWidth: 1)
                )
        }
        .buttonStyle(RetroButtonStyle())
    }
}

struct RetroButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.7 : 1.0)
    }
}

struct RetroButton_Previews: PreviewProvider {
    static var previews: some View {
        VStack {
            RetroButton(title: "Click Me", action: {})
                .frame(width: 120)
                .padding()
        }
        .background(Color.gray)
    }
}
