import Foundation
import SwiftUI

/// Service for managing user presets, including encoding/decoding shareable codes and local storage.
class PresetService {
    static let shared = PresetService()
    
    private let userDefaults = UserDefaults.standard
    private let storageKey = "ninja.saved_presets"
    private let charset = "abcdefghijklmnopqrstuvwxyz"
    private lazy var alphabet: [Character] = Array(charset)
    
    private init() {}
    
    // MARK: - Encoding & Decoding
    
    /// Encodes preset parameters into a short shareable code using optimized bit packing.
    func encode(_ parameters: PresetParameters) -> String {
        // Quantize parameters to 4-bit precision (0-15)
        let glow = Int(parameters.glowStrength * 15) & 0xF
        let grain = Int(parameters.grainStrength * 15) & 0xF
        
        // Map warmth (-1...1) to 0...1 for storage
        let normWarmth = (parameters.warmthShift + 1.0) / 2.0
        let warmth = Int(normWarmth * 15) & 0xF
        
        let filterIndex = FilterPreset.allPresets.firstIndex { $0.id == parameters.filterPresetID } ?? 0
        let safeFilterIndex = min(filterIndex, 31) & 0x1F // 5-bit max
        
        // Optimized bit packing: [filter(5):glow(4):grain(4):warmth(4)] = 17 bits total
        let packedValue = (safeFilterIndex << 12) | (glow << 8) | (grain << 4) | warmth
        return toBase26(packedValue)
    }
    
    /// Decodes a shareable code back into preset parameters using optimized bit extraction.
    func decode(_ code: String) -> PresetParameters? {
        guard let packedValue = fromBase26(code) else { return nil }
        
        // Optimized bit extraction with masking for safety
        let filterIndex = (packedValue >> 12) & 0x1F // 5 bits
        let glow = (packedValue >> 8) & 0x0F        // 4 bits
        let grain = (packedValue >> 4) & 0x0F       // 4 bits
        let warmth = packedValue & 0x0F               // 4 bits
        
        // Bounds checking for filter index
        let presets = FilterPreset.allPresets
        guard !presets.isEmpty else { return nil }
        
        let safeFilterIndex = max(0, min(filterIndex, presets.count - 1))
        let filterPreset = presets[safeFilterIndex]
        
        // Map storage 0...1 back to -1...1
        let normWarmth = Float(warmth) / 15.0
        let warmthShift = (normWarmth * 2.0) - 1.0
            
        return PresetParameters(
            glowStrength: Float(glow) / 15.0,
            grainStrength: Float(grain) / 15.0,
            warmthShift: warmthShift,
            filterPresetID: filterPreset.id
        )
    }
    
    // MARK: - Storage
    
    /// Loads all saved presets from local storage.
    func loadAll() -> [SavedPreset] {
        guard let data = userDefaults.data(forKey: storageKey),
              let presets = try? JSONDecoder().decode([SavedPreset].self, from: data) else {
            return []
        }
        return presets
    }
    
    /// Saves a set of parameters as a new preset. Returns the generated code.
    func save(_ parameters: PresetParameters) -> String {
        let code = encode(parameters)
        var all = loadAll()
        
        if let existing = all.first(where: { $0.code == code }) {
            return existing.code
        }
        
        if all.count >= 64 {
            all.removeFirst()
        }
        
        let newPreset = SavedPreset(
            id: UUID().uuidString,
            code: code,
            createdAt: Date()
        )
        
        all.append(newPreset)
        persist(all)
        return code
    }
    
    func delete(id: String) {
        var all = loadAll()
        all.removeAll { $0.id == id }
        persist(all)
    }
    
    func move(from source: IndexSet, to destination: Int) {
        var all = loadAll()
        all.move(fromOffsets: source, toOffset: destination)
        persist(all)
    }
    
    private func persist(_ presets: [SavedPreset]) {
        if let data = try? JSONEncoder().encode(presets) {
            userDefaults.set(data, forKey: storageKey)
        }
    }
    
    // MARK: - Base58 Helpers
    
    private func toBase26(_ number: Int) -> String {
        var num = number
        var result = ""
        for _ in 0..<4 {
            let index = num % 26
            result.insert(alphabet[index], at: result.startIndex)
            num /= 26
        }
        return result
    }
    
    private func fromBase26(_ string: String) -> Int? {
        guard string.count == 4 else { return nil }
        var result = 0
        for char in string {
            guard let index = alphabet.firstIndex(of: char) else { return nil }
            let offset = alphabet.distance(from: alphabet.startIndex, to: index)
            result = result * 26 + offset
        }
        return result
    }
}
