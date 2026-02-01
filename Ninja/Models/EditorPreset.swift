import Foundation

/// Parameters for a user-customized preset.
struct PresetParameters: Hashable {
    let glowStrength: Float
    let grainStrength: Float
    let warmthShift: Float
    let filterPresetID: String
}

/// A saved preset in the user's archive.
struct SavedPreset: Codable, Identifiable, Hashable {
    let id: String
    let code: String
    let createdAt: Date
}
