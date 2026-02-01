import SwiftUI

@main
struct NinjaApp: App {
    @AppStorage("appearanceMode") private var appearanceMode: AppearanceMode = .automatic
    
    var body: some Scene {
        WindowGroup {
            EditorView()
                .preferredColorScheme(appearanceMode.colorScheme)
        }
    }
}
