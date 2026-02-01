import Foundation

struct FilterPreset: Identifiable, Hashable, Codable {
    enum Category: String, CaseIterable, Codable {
        case daily = "DAILY"
        case mood = "MOOD"
        case art = "ART"
    }
    
    let id: String
    let name: String
    let category: Category
    
    // Core parameters
    var exposureBias: Float = 0.0
    var whiteBalanceTemp: Float = 6500.0
    var whiteBalanceTint: Float = 0.0
    var saturation: Float = 1.0
    var contrast: Float = 1.0
    
    // Aesthetic effects
    var bloomIntensity: Float = 0.0
    var grainIntensity: Float = 0.0
    var vignetteIntensity: Float = 0.0
    var blurRadius: Float = 0.0
}

extension FilterPreset {
    static let allPresets: [FilterPreset] = {
        if let url = Bundle.main.url(forResource: "Presets", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let presets = try? JSONDecoder().decode([FilterPreset].self, from: data),
           !presets.isEmpty {
            return presets
        }
        
        // Final fallback if JSON loading fails
        return [
            FilterPreset(
                id: "kondor_p400",
                name: "KONDOR P400",
                category: .daily,
                exposureBias: 0.2,
                whiteBalanceTemp: 6800,
                saturation: 0.9,
                contrast: 0.95,
                bloomIntensity: 0.1,
                grainIntensity: 0.08
            )
        ]
    }()
    
    static var defaultPreset: FilterPreset {
        allPresets.first(where: { $0.id == "kondor_p400" }) ?? 
        FilterPreset(id: "default", name: "DEFAULT", category: .daily)
    }
}
