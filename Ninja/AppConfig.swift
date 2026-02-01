import Foundation

struct AppConfig {
    static let appStoreID = "123456789" // Replace with your App Store ID
    static var appStoreURL: URL {
        guard let url = URL(string: "https://apps.apple.com/app/ninja/id\(appStoreID)") else {
            fatalError("Invalid app store URL")
        }
        return url
    }
    
    static var currentVersion: String {
        return Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
    }
    
    static var buildNumber: String {
        return Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
    }
}
