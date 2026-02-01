import SwiftUI
import Combine

@MainActor
class EditorViewModel: ObservableObject {
    
    // MARK: - State
    @Published var inputImage: UIImage? {
        didSet {
            updatePreviewBuffer()
        }
    }
    @Published var displayedImage: UIImage?
    @Published var isProcessing: Bool = false
    @Published var statusMessage: String = "READY"
    @Published var isShowingOriginal: Bool = false
    
    private var previewBuffer: UIImage?
    
    // UI Selection
    @Published var currentPreset: FilterPreset = .defaultPreset
    @Published var selectedCategory: FilterPreset.Category = .daily
    
    // Adjustments
    @Published var glowStrength: Float = 0.0
    @Published var grainStrength: Float = 0.0
    @Published var warmthShift: Float = 0.0 // 0.0 is neutral
    @Published var filterIntensity: Float = 1.0
    
    // Dialogs & Navigation
    @Published var savedPresets: [SavedPreset] = []
    @Published var currentCode: String = ""
    @Published var showPresetMenu: Bool = false
    @Published var showUpdateAlert: Bool = false
    @Published var showInfoView: Bool = false
    @Published var showPhotoPicker: Bool = false
    @Published var showSaveAlert: Bool = false
    
    private var cancellables = Set<AnyCancellable>()
    private var processingTask: Task<Void, Never>?
    
    // Services
    private let imageProcessor = ImageProcessingService.shared
    private let presetService = PresetService.shared
    private let updateService = UpdateService.shared
    private let memoryManager = MemoryManager.shared
    
    init() {
        setupSubscriptions()
        loadPresets()
        checkUpdates()
    }
    
    deinit {
        Task {
            await ImageProcessingService.shared.clearCache()
        }
    }
    
    private func setupSubscriptions() {
        Publishers.CombineLatest($currentPreset, $filterIntensity)
            .combineLatest(Publishers.CombineLatest3($glowStrength, $grainStrength, $warmthShift))
            .debounce(for: .milliseconds(150), scheduler: RunLoop.main)
            .sink { [weak self] _ in
                self?.requestProcessing()
                self?.updateShareCode()
            }
            .store(in: &cancellables)
            
        $inputImage
            .sink { [weak self] _ in
                self?.displayedImage = nil
                self?.resetAdjustments()
                self?.requestProcessing()
            }
            .store(in: &cancellables)
    }
    
    private func updatePreviewBuffer() {
        guard let input = inputImage else {
            previewBuffer = nil
            return
        }
        // Create 2K preview buffer for smooth editing
        previewBuffer = imageProcessor.downsample(input, to: 2048)
    }
    
    func resetAdjustments() {
        glowStrength = 0.0
        grainStrength = 0.0
        warmthShift = 0.0
        filterIntensity = 1.0
    }
    
    private func updateShareCode() {
        let params = PresetParameters(
            glowStrength: glowStrength, grainStrength: grainStrength, 
            warmthShift: warmthShift, filterPresetID: currentPreset.id
        )
        currentCode = presetService.encode(params)
    }
    
    func requestProcessing() {
        guard let input = previewBuffer ?? inputImage else { return }
        
        processingTask?.cancel()
        processingTask = Task.detached(priority: .userInitiated) {
            let adjustments = await MainActor.run { 
                PresetSystemView.AdjustmentValues(
                    glow: self.glowStrength, 
                    grain: self.grainStrength, 
                    warmth: self.warmthShift
                )
            }
            let intensity = await MainActor.run { self.filterIntensity }
            let preset = await MainActor.run { self.currentPreset }
            
            do {
                let result = try await ImageProcessingService.shared.process(
                    input, 
                    preset: preset, 
                    adjustments: adjustments,
                    intensity: intensity
                )
                
                if !Task.isCancelled {
                    await MainActor.run {
                        self.displayedImage = result
                        self.statusMessage = "APPLIED: \(preset.name)"
                        self.isProcessing = false
                    }
                }
            } catch {
                if !Task.isCancelled {
                    await MainActor.run {
                        self.statusMessage = "PROCESSING ERROR"
                        self.isProcessing = false
                    }
                }
            }
        }
    }
    
    // MARK: - Presets
    
    // MARK: - Header Logic
    @Published var headerMessage: String?
    
    private var headerMessageTask: Task<Void, Never>?
    
    func flashHeaderMessage(_ message: String, duration: TimeInterval = 2.5) {
        headerMessageTask?.cancel()
        headerMessage = message
        headerMessageTask = Task {
            try? await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
            await MainActor.run {
                self.headerMessage = nil
            }
        }
    }

    func loadPresets() {
        savedPresets = presetService.loadAll()
    }
    
    func savePreset() {
        let params = PresetParameters(
            glowStrength: glowStrength,
            grainStrength: grainStrength,
            warmthShift: warmthShift,
            filterPresetID: currentPreset.id
        )
        let rawCode = presetService.encode(params)
        // Ensure lowercase and 4 chars if possible, dependent on service but UI requests lowercase
        currentCode = rawCode.lowercased() 
        
        _ = presetService.save(params)
        loadPresets()
        statusMessage = "PRESET SAVED"
        flashHeaderMessage("SAVED: \(currentCode.prefix(4))")
    }
    
    func applyPreset(code: String) {
        let cleanCode = code.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        
        guard let params = presetService.decode(cleanCode) else {
            statusMessage = "INVALID CODE"
            flashHeaderMessage("NO SUCH CODE")
            return
        }
        
        if let filter = FilterPreset.allPresets.first(where: { $0.id == params.filterPresetID }) {
            currentPreset = filter
        }
        
        glowStrength = params.glowStrength
        grainStrength = params.grainStrength
        warmthShift = params.warmthShift
        statusMessage = "CODE APPLIED"
        
        // Show success code in header
        flashHeaderMessage("CODE: \(cleanCode.prefix(4))")
    }
    
    func deletePresets(at offsets: IndexSet) {
        let presetsToDelete = offsets.map { savedPresets[$0] }
        for preset in presetsToDelete {
            presetService.delete(id: preset.id)
        }
        loadPresets()
        statusMessage = "PRESET DELETED"
    }
    
    func movePresets(from source: IndexSet, to destination: Int) {
        presetService.move(from: source, to: destination)
        loadPresets()
    }
    
    // MARK: - File Operations
    
    func saveToPhotos() {
        guard let image = displayedImage else { return }
        statusMessage = "SAVING..."
        
        let saver = ImageSaver()
        saver.writeToPhotoAlbum(image: image) { [weak self] in
            self?.statusMessage = "DISK WRITE COMPLETE"
            self?.showSaveAlert = true
        } onError: { [weak self] _ in
            self?.statusMessage = "SAVE FAILED"
        }
    }
    
    // MARK: - System
    
    private func checkUpdates() {
        Task {
            if await updateService.checkForUpdates(
                currentVersion: AppConfig.currentVersion,
                appStoreID: AppConfig.appStoreID
            ) != nil {
                showUpdateAlert = true
            }
        }
    }
    
    func sharePreset(code: String) {
        let url: URL = AppConfig.appStoreURL
        ShareService.shared.share(code: code, appStoreURL: url)
    }
}
