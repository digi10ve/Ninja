import SwiftUI
import UIKit

/// A service for sharing preset codes via system share sheet.
class ShareService {
    static let shared = ShareService()
    
    private init() {}
    
    /// Spawns a system share sheet for the given preset code.
    func share(code: String, appStoreURL: URL) {
        let message = "Check out my Ninja photo preset!\n\nCode: \(code)\n\nDownload Ninja on the App Store: " +
                     "\(appStoreURL.absoluteString)"
        
        let activityVC = UIActivityViewController(
            activityItems: [message],
            applicationActivities: nil
        )
        
        // Handle iPad popover
        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootVC = scene.windows.first?.rootViewController {
            
            if let popover = activityVC.popoverPresentationController {
                popover.sourceView = rootVC.view
                popover.sourceRect = CGRect(x: rootVC.view.bounds.midX, y: rootVC.view.bounds.midY, width: 0, height: 0)
                popover.permittedArrowDirections = []
            }
            
            rootVC.present(activityVC, animated: true)
        }
    }
}
