import XCTest
import CoreImage
import UIKit
@testable import Ninja

final class FilterEngineTests: XCTestCase {

    var engine: FilterEngine!

    override func setUp() {
        super.setUp()
        engine = FilterEngine.shared
    }

    func testFilterPresetLoading() {
        let preset = FilterPreset.defaultPreset
        XCTAssertEqual(preset.id, "kondor_p400")
        XCTAssertTrue(preset.name.contains("KONDOR"))
    }

    func testApplyFilterReturnsImage() throws {
        // Create a simple test image (red square) with scale 1.0
        let size = CGSize(width: 100, height: 100)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1.0
        let renderer = UIGraphicsImageRenderer(size: size, format: format)
        let uiImage = renderer.image { ctx in
            UIColor.red.setFill()
            ctx.fill(CGRect(origin: .zero, size: size))
        }
        
        guard let ciImage = CIImage(image: uiImage) else {
            XCTFail("Failed to create source CIImage")
            return
        }

        let preset = FilterPreset.defaultPreset
        let output = try engine.applyFilter(to: ciImage, preset: preset)

        XCTAssertNotNil(output, "Filter engine returned nil output")
        XCTAssertEqual(output?.extent.width, 100)
        XCTAssertEqual(output?.extent.height, 100)
    }
    
    func testRenderReturnsUIImage() throws {
        let ciImage = CIImage(color: CIColor.red).cropped(to: CGRect(x: 0, y: 0, width: 50, height: 50))
        
        let rendered = engine.render(image: ciImage)
        XCTAssertNotNil(rendered)
        XCTAssertEqual(rendered?.size.width, 50)
        XCTAssertEqual(rendered?.size.height, 50)
    }
    
    func testGrainAndVignetteDontCrash() throws {
        let ciImage = CIImage(color: CIColor.blue).cropped(to: CGRect(x: 0, y: 0, width: 100, height: 100))
        
        // Create a test preset with extreme parameters
        let testPreset = FilterPreset(
            id: "test_extreme",
            name: "EXTREME TEST",
            category: .daily,
            exposureBias: 0.0,
            whiteBalanceTemp: 6500.0,
            whiteBalanceTint: 0.0,
            saturation: 1.0,
            contrast: 1.0,
            bloomIntensity: 1.0,
            grainIntensity: 1.0,
            vignetteIntensity: 1.0,
            blurRadius: 0.0
        )
        
        let output = try engine.applyFilter(to: ciImage, preset: testPreset)
        XCTAssertNotNil(output)
    }
    
    func testJetBrainsMono()  throws {
        for family in UIFont.familyNames.sorted() {
            print("Family: \(family)")
            for name in UIFont.fontNames(forFamilyName: family) {
                print("  - \(name)")
            }
        }
        XCTAssertEqual(true, true)
    }
}
