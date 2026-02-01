import SwiftUI
import CoreImage
import CoreImage.CIFilterBuiltins

/// Errors related to image processing.
enum ImageProcessingError: Error, LocalizedError {
    case invalidInput
    case processingFailed(String)
    case contextCreationFailed
    case imageTooLarge
    case memoryLimitExceeded
    
    var errorDescription: String? {
        switch self {
        case .invalidInput: return "Invalid input image."
        case .processingFailed(let reason): return "Processing failed: \(reason)"
        case .contextCreationFailed: return "Failed to create rendering context."
        case .imageTooLarge: return "Image dimensions exceed system limits."
        case .memoryLimitExceeded: return "Memory limit exceeded during operation."
        }
    }
}

/// A service responsible for applying photographic filters and aesthetic effects.
class ImageProcessingService {
    static let shared = ImageProcessingService()
    
    private let engine = FilterEngine.shared
    private let context: CIContext
    private var noiseTexture: CIImage?
    private let cache: NSCache<NSString, UIImage>
    
    // Memory management constants
    private let maxMemoryUsage: Int = 80 * 1024 * 1024 // 80MB
    private let maxImageSize: Int = 4096 // Maximum dimension
    private let maxPixels: Int64 = 16_777_216 // 16MP (4096x4096)
    
    private init() {
        self.context = CIContext(options: [
            .useSoftwareRenderer: false,
            .cacheIntermediates: false,
            .priorityRequestLow: true,
            .allowLowPower: true
        ])
        
        // Generate noise texture synchronously during initialization
        let noiseFilter = CIFilter.randomGenerator()
        self.noiseTexture = noiseFilter.outputImage
        
        let newCache = NSCache<NSString, UIImage>()
        newCache.countLimit = 30
        newCache.totalCostLimit = maxMemoryUsage
        self.cache = newCache
    }
    
    /// Processes an image with a specific preset and custom adjustments.
    func process(
        _ image: UIImage, 
        preset: FilterPreset, 
        adjustments: PresetSystemView.AdjustmentValues,
        intensity: Float = 1.0
    ) async throws -> UIImage {
        try validateImageSize(image)
        
        // Cache key includes intensity now
        let cacheKey = "\(preset.id)-\(adjustments.glow)-\(adjustments.grain)-\(adjustments.warmth)-\(intensity)" as NSString
        if let cached = cache.object(forKey: cacheKey) {
            return cached
        }
        
        let source = image
        guard let ciInput = CIImage(image: source) ?? (source.cgImage.map { CIImage(cgImage: $0) }) else {
            throw ImageProcessingError.invalidInput
        }
        
        var effective = preset
        // Glow & Grain logic remains same
        effective.bloomIntensity = preset.bloomIntensity + (adjustments.glow * 0.5)
        effective.grainIntensity = preset.grainIntensity + (adjustments.grain * 0.3)
        // Warmth: 0 is neutral. <0 is Cool, >0 is Warm. Range approx +/- 2000K
        // Input range is -1.0 to 1.0
        effective.whiteBalanceTemp -= (adjustments.warmth * 2000) 
        
        guard let filteredCI = try engine.applyFilter(to: ciInput, preset: effective) else {
            throw ImageProcessingError.processingFailed("Filter engine failed.")
        }
        
        // Blend based on intensity (Mix)
        // 0.0 = Original (ciInput), 1.0 = Filtered (filteredCI)
        let outputCI: CIImage
        if abs(intensity - 1.0) < 0.01 {
            outputCI = filteredCI
        } else {
            // Manual linear interpolation: output = original * (1 - amount) + filtered * amount
            outputCI = filteredCI.applyingFilter("CIDissolveTransition", parameters: [
                "inputImage": ciInput,   // The "target" to transition TO (wait, dissolve is Time-based)
                // Actually CIBlendWithMask is overkill. 
                // Let's use colormatrix or simple mixing. 
                // Simplest is weighted addition if we assume standard opacities, but Dissolve isn't right for separate images.
                // Let's use (Filtered * I) + (Original * (1-I))
                // Actually, CoreImage has 'CIMix' via kernels, but let's stick to standard filters.
                // "CISourceOverCompositing" with an opacity filter on the top layer is easiest.
                
                "inputTargetImage": filteredCI, 
                "inputTime": NSNumber(value: intensity)
            ])
            // Wait, CIDissolveTransition is: inputImage*(1-t) + inputTargetImage*t.
            // So if T=1, we get Target (Filtered). If T=0, we get Input (Original). 
            // This is exactly what we want.
        }
        
        guard let finalImage = engine.render(image: outputCI) else {
            throw ImageProcessingError.processingFailed("Render failure.")
        }
        
        let imageCost = calculateImageMemoryCost(finalImage)
        cache.setObject(finalImage, forKey: cacheKey, cost: imageCost)
        return finalImage
    }
    
    private func validateImageSize(_ image: UIImage) throws {
        let size = image.size
        let pixels = Int64(size.width * size.height)
        
        if pixels > maxPixels || size.width > CGFloat(maxImageSize) || size.height > CGFloat(maxImageSize) {
            throw ImageProcessingError.imageTooLarge
        }
    }
    
    func downsample(_ image: UIImage, to maxSize: Int = 2048) -> UIImage {
        let size = image.size
        let maxDim = max(size.width, size.height)
        
        guard maxDim > CGFloat(maxSize) else { return image }
        
        let scale = CGFloat(maxSize) / maxDim
        let newSize = CGSize(width: size.width * scale, height: size.height * scale)
        
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1.0
        let renderer = UIGraphicsImageRenderer(size: newSize, format: format)
        
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: newSize))
        }
    }
    
    private func calculateImageMemoryCost(_ image: UIImage) -> Int {
        Int(image.size.width * image.size.height * 4)
    }
    
    func clearCache() {
        cache.removeAllObjects()
    }
}
