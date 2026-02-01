import SwiftUI
import UIKit

/// A utility class for monitoring and managing memory usage in the Ninja app.
class MemoryManager {
    static let shared = MemoryManager()
    
    private var memoryWarningObserver: NSObjectProtocol?
    
    private init() {
        setupMemoryWarningHandling()
    }
    
    deinit {
        removeMemoryWarningObserver()
    }
    
    // MARK: - Memory Warning Handling
    
    private func setupMemoryWarningHandling() {
        memoryWarningObserver = NotificationCenter.default.addObserver(
            forName: UIApplication.didReceiveMemoryWarningNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.handleMemoryWarning()
        }
    }
    
    private func removeMemoryWarningObserver() {
        if let observer = memoryWarningObserver {
            NotificationCenter.default.removeObserver(observer)
            memoryWarningObserver = nil
        }
    }
    
    private func handleMemoryWarning() {
        // Clean up resources on memory warning
        ImageProcessingService.shared.clearCache()
        
        autoreleasepool {
            // Clear temporary scope
        }
    }
    
    // MARK: - Memory Monitoring
    
    func getCurrentMemoryUsage() -> UInt64 {
        var info = mach_task_basic_info()
        var count = mach_msg_type_number_t(MemoryLayout<mach_task_basic_info>.size) / 4
        
        let kerr: kern_return_t = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: 1) {
                task_info(mach_task_self_,
                         task_flavor_t(MACH_TASK_BASIC_INFO),
                         $0,
                         &count)
            }
        }
        
        if kerr == KERN_SUCCESS {
            return info.resident_size
        }
        return 0
    }
    
    func getFormattedMemoryUsage() -> String {
        let bytes = getCurrentMemoryUsage()
        let megabytes = Double(bytes) / (1024 * 1024)
        return String(format: "%.1f MB", megabytes)
    }
    
    static func cleanup() {
        ImageProcessingService.shared.clearCache()
        
        autoreleasepool {
            // Temporary cleanup scope
        }
    }
    
    // MARK: - Debug Methods
    
    func logMemoryUsage(context: String = "") {
        let usage = getFormattedMemoryUsage()
        // Performance logging
        print("MEMORY STATUS [\(context)]: \(usage)")
    }
}
