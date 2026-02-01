import SwiftUI
import CoreImage
import CoreImage.CIFilterBuiltins

/// The core image processing engine using Metal-backed Core Image.
final class FilterEngine {
    static let shared = FilterEngine()
    
    private let context: CIContext
    private var noiseTexture: CIImage?
    
    private init() {
        self.context = CIContext(options: [
            .useSoftwareRenderer: false,
            .cacheIntermediates: false,
            .priorityRequestLow: true,
            .allowLowPower: true
        ])
        
        // Generate noise texture once
        let noiseFilter = CIFilter.randomGenerator()
        self.noiseTexture = noiseFilter.outputImage
    }
    
    /// Applies a preset to a CIImage.
    func applyFilter(to input: CIImage, preset: FilterPreset) throws -> CIImage? {
        var result = input
        
        result = try applyExposureFilter(to: result, preset: preset)
        result = try applyWhiteBalanceFilter(to: result, preset: preset)
        result = try applyBloomFilter(to: result, preset: preset, originalExtent: input.extent)
        result = try applyColorControls(to: result, preset: preset)
        result = try applyVignetteFilter(to: result, preset: preset)
        result = try applyGrainFilter(to: result, preset: preset, originalExtent: input.extent)
        
        return result
    }
    
    private func applyExposureFilter(to input: CIImage, preset: FilterPreset) throws -> CIImage {
        guard abs(preset.exposureBias) > 0.01 else { return input }
        
        let filter = CIFilter.exposureAdjust()
        filter.inputImage = input
        filter.ev = preset.exposureBias
        return filter.outputImage ?? input
    }
    
    private func applyWhiteBalanceFilter(to input: CIImage, preset: FilterPreset) throws -> CIImage {
        guard abs(preset.whiteBalanceTemp - 6500) > 10 || abs(preset.whiteBalanceTint) > 1 else { return input }
        
        let filter = CIFilter.temperatureAndTint()
        filter.inputImage = input
        filter.neutral = CIVector(x: 6500, y: 0)
        filter.targetNeutral = CIVector(x: CGFloat(preset.whiteBalanceTemp), y: CGFloat(preset.whiteBalanceTint))
        return filter.outputImage ?? input
    }
    
    private func applyBloomFilter(to input: CIImage, preset: FilterPreset, originalExtent: CGRect) throws -> CIImage {
        guard preset.bloomIntensity > 0 else { return input }
        
        let filter = CIFilter.bloom()
        filter.inputImage = input
        filter.intensity = preset.bloomIntensity * 1.5
        filter.radius = 10.0
        return filter.outputImage?.cropped(to: originalExtent) ?? input
    }
    
    private func applyColorControls(to input: CIImage, preset: FilterPreset) throws -> CIImage {
        let controls = CIFilter.colorControls()
        controls.inputImage = input
        controls.saturation = preset.saturation
        controls.contrast = preset.contrast
        return controls.outputImage ?? input
    }
    
    private func applyVignetteFilter(to input: CIImage, preset: FilterPreset) throws -> CIImage {
        guard preset.vignetteIntensity > 0 else { return input }
        
        let filter = CIFilter.vignette()
        filter.inputImage = input
        filter.intensity = preset.vignetteIntensity * 2.0
        filter.radius = 1.5
        return filter.outputImage ?? input
    }
    
    private func applyGrainFilter(to input: CIImage, preset: FilterPreset, originalExtent: CGRect) throws -> CIImage {
        guard preset.grainIntensity > 0.01, let noise = noiseTexture else { return input }
        
        let matrix = CIFilter.colorMatrix()
        matrix.inputImage = noise
        matrix.rVector = CIVector(x: 0.33, y: 0, z: 0, w: 0)
        matrix.gVector = CIVector(x: 0.33, y: 0, z: 0, w: 0)
        matrix.bVector = CIVector(x: 0.33, y: 0, z: 0, w: 0)
        
        guard let grayNoise = matrix.outputImage else { return input }
        
        let opacity = CIFilter.colorMatrix()
        opacity.inputImage = grayNoise.cropped(to: originalExtent)
        opacity.aVector = CIVector(x: 0, y: 0, z: 0, w: CGFloat(preset.grainIntensity * 0.4))
        
        guard let grainOverlay = opacity.outputImage else { return input }
        
        let blend = CIFilter.sourceOverCompositing()
        blend.inputImage = grainOverlay
        blend.backgroundImage = input
        return blend.outputImage ?? input
    }
    
    /// Renders a CIImage to a UIImage.
    func render(image: CIImage) -> UIImage? {
        guard let cgImage = context.createCGImage(image, from: image.extent) else { return nil }
        return UIImage(cgImage: cgImage)
    }
}
