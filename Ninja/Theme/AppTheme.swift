import SwiftUI

// Theme constants and utilities with enhanced dynamic dark mode support.
struct RetroTheme {
    static var background: Color {
        Color(UIColor { trait in
            trait.userInterfaceStyle == .dark 
                ? UIColor(red: 0.12, green: 0.12, blue: 0.14, alpha: 1.0) // Softer Graphite
                : UIColor(red: 0.95, green: 0.95, blue: 0.96, alpha: 1.0) // Soft Light
        })
    }
    
    static var panel: Color {
        Color(UIColor { trait in
            trait.userInterfaceStyle == .dark
                ? UIColor(red: 0.22, green: 0.22, blue: 0.25, alpha: 1.0) // Lighter Gray for panels
                : UIColor(red: 0.88, green: 0.88, blue: 0.90, alpha: 1.0) // Classic Gray
        })
    }
    
    static var text: Color {
        Color(UIColor { trait in
            trait.userInterfaceStyle == .dark ? .white : .black
        })
    }
    
    static var border: Color { text.opacity(0.3) }
    
    static let accentBlue = Color(red: 0.2, green: 0.4, blue: 0.8)  // Muted cobalt blue
    static let lcdGreen = Color(red: 0.3, green: 0.9, blue: 0.2)     // Desaturated LCD green
    
    // Muted brand colors for controls
    static let mutedGold = Color(red: 0.75, green: 0.65, blue: 0.25)  // More muted gold
    static let mutedSage = Color(red: 0.45, green: 0.65, blue: 0.45)  // Softer sage
    static let mutedRose = Color(red: 0.65, green: 0.35, blue: 0.35)  // More muted rose
    
    static let cornerRadius: CGFloat = 16
    static let standardPadding: CGFloat = 12
    static let borderWidth: CGFloat = 1
}

enum AppearanceMode: String, CaseIterable {
    case automatic = "SYSTEM"
    case light = "LIGHT"
    case dark = "DARK"
    
    var colorScheme: ColorScheme? {
        switch self {
        case .automatic: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

struct RetroBorderModifier: ViewModifier {
    var style: BorderStyle = .outset
    
    func body(content: Content) -> some View {
        content
            .padding(8)
            .background(RetroTheme.panel)
            .overlay(
                Rectangle()
                    .stroke(RetroTheme.border, lineWidth: RetroTheme.borderWidth)
            )
    }
}

enum BorderStyle {
    case outset, inset
}

extension View {
    func retroPanel(style: BorderStyle = .outset) -> some View {
        self.modifier(RetroBorderModifier(style: style))
    }
    
    func appBackground() -> some View {
        self.background(RetroTheme.background.ignoresSafeArea())
    }
}
