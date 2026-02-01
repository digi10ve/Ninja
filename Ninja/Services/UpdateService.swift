import Foundation

/// App Store API response models
struct AppStoreResponse: Codable {
    let results: [AppStoreResult]
}

struct AppStoreResult: Codable {
    let version: String
}

/// Service for checking app updates via App Store.
class UpdateService {
    static let shared = UpdateService()
    
    private init() {}
    
    /// Checks for a new version of app.
    func checkForUpdates(currentVersion: String, appStoreID: String) async -> String? {
        guard let url = URL(string: "https://itunes.apple.com/lookup?id=\(appStoreID)") else {
            return nil
        }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let response = try JSONDecoder().decode(AppStoreResponse.self, from: data)
            
            if let latestVersion = response.results.first?.version {
                if isVersion(_: latestVersion, newerThan: currentVersion) {
                    return latestVersion
                }
            }
        } catch {
            print("Update check error: \(error.localizedDescription)")
        }
        
        return nil
    }
    
    private func isVersion(_ version1: String, newerThan version2: String) -> Bool {
        return version1.compare(version2, options: .numeric) == .orderedDescending
    }
}
