import SwiftUI
import CoreImage

/// Service for generating and caching preset preview thumbnails.
class ThumbnailService {
    static let shared = ThumbnailService()
    
    private let cache: NSCache<NSString, UIImage>
    private let context: CIContext
    
    private init() {
        self.context = CIContext(options: [
            .useSoftwareRenderer: false,
            .cacheIntermediates: false,
            .priorityRequestLow: true
        ])
        
        let newCache = NSCache<NSString, UIImage>()
        newCache.countLimit = 50
        newCache.totalCostLimit = 10 * 1024 * 1024 // 10MB
        self.cache = newCache
        
        // Clear cache on memory warning
        NotificationCenter.default.addObserver(
            forName: UIApplication.didReceiveMemoryWarningNotification,
            object: nil,
            queue: .main
        ) { _ in
            ThumbnailService.shared.clearCache()
        }
    }
    
    /// Generates a preview thumbnail for a given preset.
    func generateThumbnail(
        for preset: FilterPreset,
        adjustments: PresetSystemView.AdjustmentValues,
        baseImage: UIImage
    ) async -> UIImage {
        let cacheKey = "\(preset.id)-\(adjustments.glow)-\(adjustments.grain)-\(adjustments.warmth)" as NSString
        
        if let cached = cache.object(forKey: cacheKey) {
            return cached
        }
        
        // Create small preview size (80x80)
        let thumbnailSize = CGSize(width: 80, height: 80)
        let thumbnail = createThumbnail(baseImage, size: thumbnailSize)
        
        guard let ciInput = CIImage(image: thumbnail) else {
            return baseImage
        }
        
        // Apply filters with optimized settings for thumbnails
        var effective = preset
        effective.bloomIntensity *= (adjustments.glow * 2.0)
        effective.grainIntensity *= (adjustments.grain * 2.0)
        effective.whiteBalanceTemp += ((0.5 - adjustments.warmth) * 3000)
        
        let outputCI = applyFilters(to: ciInput, with: effective)
        let thumbnailImage = render(outputCI, size: thumbnailSize) ?? thumbnail
        
        let imageCost = Int(thumbnailSize.width * thumbnailSize.height * 4)
        cache.setObject(thumbnailImage, forKey: cacheKey, cost: imageCost)
        
        return thumbnailImage
    }
    
    private func createThumbnail(_ image: UIImage, size: CGSize) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
    }
    
    private func applyFilters(to input: CIImage, with preset: FilterPreset) -> CIImage {
        var result = input
        
        if abs(preset.exposureBias) > 0.01 {
            let filter = CIFilter.exposureAdjust()
            filter.inputImage = result
            filter.ev = preset.exposureBias
            result = filter.outputImage ?? result
        }
        
        if abs(preset.whiteBalanceTemp - 6500) > 10 || abs(preset.whiteBalanceTint) > 1 {
            let filter = CIFilter.temperatureAndTint()
            filter.inputImage = result
            filter.neutral = CIVector(x: 6500, y: 0)
            filter.targetNeutral = CIVector(x: CGFloat(preset.whiteBalanceTemp), y: CGFloat(preset.whiteBalanceTint))
            result = filter.outputImage ?? result
        }
        
        let controls = CIFilter.colorControls()
        controls.inputImage = result
        controls.saturation = preset.saturation
        controls.contrast = preset.contrast
        result = controls.outputImage ?? result
        
        if preset.vignetteIntensity > 0 {
            let filter = CIFilter.vignette()
            filter.inputImage = result
            filter.intensity = preset.vignetteIntensity * 2.0
            filter.radius = 1.5
            result = filter.outputImage ?? result
        }
        
        return result
    }
    
    private func render(_ image: CIImage, size: CGSize) -> UIImage? {
        let scaleX = size.width / image.extent.width
        let scaleY = size.height / image.extent.height
        let scaled = image.transformed(by: CGAffineTransform(scaleX: scaleX, y: scaleY))
        guard let cgImage = context.createCGImage(scaled, from: scaled.extent) else { return nil }
        return UIImage(cgImage: cgImage)
    }
    
    func clearCache() {
        cache.removeAllObjects()
    }
}
