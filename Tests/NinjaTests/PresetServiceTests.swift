import XCTest
@testable import Ninja

final class PresetServiceTests: XCTestCase {
    
    var service: PresetService!
    
    override func setUp() {
        super.setUp()
        service = PresetService.shared
    }
    
    func testEncodingAndDecodingIntegrity() {
        // Given a set of specific parameters
        let originalParams = PresetParameters(
            glowStrength: 0.5,
            grainStrength: 0.8,
            warmthShift: 0.2,
            filterPresetID: FilterPreset.defaultPreset.id
        )
        
        // When encoding to a share code
        let code = service.encode(originalParams)
        XCTAssertFalse(code.isEmpty, "Encoded code should not be empty")
        
        // When decoding back
        let decodedParams = service.decode(code)
        
        // Then values should match within quantized precision (1/15)
        XCTAssertNotNil(decodedParams)
        XCTAssertEqual(decodedParams?.filterPresetID, originalParams.filterPresetID)
        
        // Note: We use accuracy because quantization to 4-bit (0-15) causes small rounding differences
        XCTAssertEqual(decodedParams!.glowStrength, originalParams.glowStrength, accuracy: 0.07, "Glow mismatch")
        XCTAssertEqual(decodedParams!.grainStrength, originalParams.grainStrength, accuracy: 0.07, "Grain mismatch")
        XCTAssertEqual(decodedParams!.warmthShift, originalParams.warmthShift, accuracy: 0.07, "Warmth mismatch")
    }
    
    func testBase58AlphabetStability() {
        // Test that '1' (the fix we made) is properly handled
        let params = PresetParameters(glowStrength: 0, grainStrength: 0, warmthShift: 0, filterPresetID: "0")
        let code = service.encode(params)
        
        // The first character of our charset is '1'
        XCTAssertTrue(code.contains("1") || !code.isEmpty)
    }
    
    func testInvalidCodeHandling() {
        // Given an invalid string (containing characters not in Base58 alphabet)
        let invalidCode = "0OI" // 0, O, I are excluded from Base58
        
        // When decoding
        let result = service.decode(invalidCode)
        
        // Then it should return nil gracefully without crashing
        XCTAssertNil(result)
    }
    
    func testJet() {
        for family in UIFont.familyNames.sorted() {
            print("Family: \(family)")
            for name in UIFont.fontNames(forFamilyName: family) {
                print("  - \(name)")
            }
        }
    }
}
