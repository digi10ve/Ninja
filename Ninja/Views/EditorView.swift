import SwiftUI
import PhotosUI

/// The primary view for the Ninja photo editor.
struct EditorView: View {
    @StateObject private var viewModel = EditorViewModel()
    @AppStorage("appearanceMode") private var appearanceMode: AppearanceMode = .automatic
    
    var body: some View {
        ZStack {
            RetroTheme.background.ignoresSafeArea()
            
            VStack(spacing: 8) {
                headerSection
                viewportSection
                controlCenterSection
                footerSection
            }
            .padding(RetroTheme.standardPadding)
            .background(RetroTheme.background)
            .cornerRadius(RetroTheme.cornerRadius)
            .padding(RetroTheme.standardPadding)
        }
        .overlay(infoOverlay)
        .overlay(presetOverlay)
        .sheet(isPresented: $viewModel.showPhotoPicker) { PhotoPickerView(selectedImage: $viewModel.inputImage) }
        .alert("SAVE COMPLETE", isPresented: $viewModel.showSaveAlert, actions: {
            Button("OK") { }
        }, message: {
            Text("Code: \(viewModel.currentCode)")
        })
        .alert("Update Available", isPresented: $viewModel.showUpdateAlert, actions: {
            Button("Update Now") {
                UIApplication.shared.open(AppConfig.appStoreURL)
            }
            Button("Later", role: .cancel) { }
        }, message: {
            Text("A newer version of Ninja is available. Please update for the best experience.")
        })
        .preferredColorScheme(appearanceMode.colorScheme)
    }
}

// MARK: - Subviews

private extension EditorView {
    
    var headerSection: some View {
        HStack(spacing: 8) {
            Text("NINJA")
                .font(.custom("Helvetica Neue", size: 22))
                .fontWeight(.semibold)
                .foregroundColor(.blue)
                .italic()
                .frame(width: 80, alignment: .leading)
            
            Spacer()
            
            Button(action: { viewModel.showPresetMenu = true }) {
                Text("PRESETS [\(viewModel.savedPresets.count)]")
                    .font(.custom("Helvetica Neue", size: 10))
                    .fontWeight(.medium)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 4)
                    .frame(minWidth: 120, alignment: .center)
                    .background(Color.black)
                    .foregroundColor(RetroTheme.lcdGreen)
                    .border(RetroTheme.border, width: 1)
            }
            
            Spacer()
            
            Button(action: { viewModel.showInfoView = true }) {
                Text("SYSTEM")
                    .font(.custom("Helvetica Neue", size: 10))
                    .fontWeight(.medium)
                    .foregroundColor(RetroTheme.accentBlue)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 4)
                    .background(RetroTheme.panel)
                    .overlay(Rectangle().stroke(RetroTheme.border, lineWidth: 1))
            }
            .frame(width: 80, alignment: .trailing)
        }
        .padding(.vertical, 4)
        .padding(.horizontal, 6)
        .retroPanel(style: .outset)
    }
    
    var viewportSection: some View {
        ZoomableScrollView {
            ZStack {
                Color.black
                
                let targetImage = (viewModel.isShowingOriginal ? 
                                   viewModel.inputImage : viewModel.displayedImage) ?? viewModel.inputImage
                LazyImageView(targetImage)
                    .padding(4)
                    .onLongPressGesture(minimumDuration: 0.1, pressing: { isPressing in
                        if viewModel.inputImage != nil {
                            viewModel.isShowingOriginal = isPressing
                        }
                    }, perform: {})
                    .overlay(targetImage == nil ? emptyViewportPrompt : nil)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .retroPanel(style: .inset)
        .overlay(originalLabelOverlay)
    }
    
    var emptyViewportPrompt: some View {
        VStack(spacing: 8) {
            Image(systemName: "camera.shutter.button")
                .font(.system(size: 40))
                .foregroundColor(.gray)
            Text("WAITING FOR INPUT")
                .font(.custom("Helvetica Neue", size: 14))
                .fontWeight(.medium)
                .foregroundColor(.green)
                .fixedSize(horizontal: true, vertical: false)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
    }
    
    var originalLabelOverlay: some View {
        Group {
            if viewModel.isShowingOriginal {
                Text(" ORIGINAL SOURCE ")
                    .font(.custom("Helvetica Neue", size: 12))
                    .fontWeight(.medium)
                    .background(Color.red)
                    .foregroundColor(.white)
                    .padding(8)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            }
        }
    }
    
    var controlCenterSection: some View {
        VStack(spacing: 15) {
            // Categories
            HStack(spacing: 8) {
                ForEach(FilterPreset.Category.allCases, id: \.self) { category in
                    CategoryTab(title: category.rawValue, category: category, selected: $viewModel.selectedCategory)
                }
            }
            
            // Preset Rack
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(FilterPreset.allPresets.filter { $0.category == viewModel.selectedCategory }) { preset in
                        Button(action: { viewModel.currentPreset = preset }) {
                            Text(preset.name)
                                .font(.custom("Helvetica Neue", size: 11))
                                .fontWeight(.medium)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(viewModel.currentPreset.id == preset.id ? Color.yellow : RetroTheme.panel)
                                .foregroundColor(viewModel.currentPreset.id == preset.id ? .black : RetroTheme.text)
                                .border(RetroTheme.border, width: 1)
                        }
                    }
                }
                .padding(.vertical, 8)
                .padding(.horizontal, 12)
            }
            .mask(
                LinearGradient(
                    gradient: Gradient(stops: [
                        .init(color: .clear, location: 0),
                        .init(color: .black, location: 0.05),
                        .init(color: .black, location: 0.95),
                        .init(color: .clear, location: 1)
                    ]),
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .background(RetroTheme.background.opacity(0.5))
            .retroPanel(style: .inset)
            
            // Adjustments
            HStack(spacing: 12) {
                AdjustmentSlider(label: "GLOW", value: $viewModel.glowStrength, color: RetroTheme.mutedGold)
                AdjustmentSlider(label: "GRAIN", value: $viewModel.grainStrength, color: RetroTheme.mutedSage)
                AdjustmentSlider(label: "WARMTH", value: $viewModel.warmthShift, 
                                 color: viewModel.warmthShift < 0.0 ? .cyan : .orange, // Check against 0.0 now
                                 range: -1...1) // Bipolar range
            }
            
            // Main Actions
            HStack(spacing: 8) { // Matches Category HStack spacing
                ZStack {
                    RetroButton(title: "IMPORT", action: { viewModel.showPhotoPicker = true })
                        .frame(width: 80)
                        .offset(y: 5)
                }
                .frame(maxWidth: .infinity)
                
                AdjustmentSlider(label: "MIX", value: $viewModel.filterIntensity, color: .white)
                    .frame(maxWidth: .infinity) 
                    .offset(y: -5)
                
                ZStack {
                    RetroButton(title: "EXPORT", action: { viewModel.saveToPhotos() })
                        .frame(width: 80)
                        .offset(y: 5)
                        .disabled(viewModel.displayedImage == nil)
                        .opacity(viewModel.displayedImage == nil ? 0.5 : 1.0)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(10)
        .retroPanel(style: .outset)
    }
    
    var footerSection: some View {
        ZStack {
            HStack(spacing: 0) {
                Text("[\(viewModel.currentPreset.name)]")
                    .font(.custom("Helvetica Neue", size: 9))
                    .fontWeight(.bold)
                    .padding(.leading, 8)
                
                Spacer()
                
                statBlock(label: "MIX", value: viewModel.filterIntensity, width: 50, signed: false)
                    .padding(.trailing, 8)
            }
            
            HStack(spacing: 0) {
                statBlock(label: "GLW", value: viewModel.glowStrength, width: 48)
                statBlock(label: "GRN", value: viewModel.grainStrength, width: 48)
                statBlock(label: "TMP", value: viewModel.warmthShift, width: 48)
            }
        }
        .foregroundColor(RetroTheme.lcdGreen)
        .frame(height: 20)
        .background(Color.black)
        .retroPanel(style: .outset)
    }
    
    private func statBlock(label: String, value: Float, width: CGFloat, signed: Bool = true) -> some View {
        HStack(spacing: 0) {
            Text("|")
                .font(.system(size: 9))
                .opacity(0.4)
                .frame(width: 1)
            
            // Format: +50 vs 50%
            let valStr = signed ? String(format: "%+.0f", value * 100) : "\(Int(value * 100))%"
            Text("\(label):\(valStr)")
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .frame(width: width, alignment: .center)
        }
    }
    
    var presetOverlay: some View {
        Group {
            if viewModel.showPresetMenu {
                Color.black.opacity(0.3)
                    .ignoresSafeArea()
                    .onTapGesture { viewModel.showPresetMenu = false }
                
                PresetSystemView(
                    isPresented: $viewModel.showPresetMenu,
                    savedPresets: viewModel.savedPresets,
                    currentCode: $viewModel.currentCode,
                    inputImage: viewModel.inputImage,
                    currentPreset: viewModel.currentPreset,
                    adjustments: PresetSystemView.AdjustmentValues(
                        glow: viewModel.glowStrength, 
                        grain: viewModel.grainStrength, 
                        warmth: viewModel.warmthShift
                    ),
                    onSave: { viewModel.savePreset() },
                    onLoad: { code in viewModel.applyPreset(code: code) },
                    onDelete: { offsets in viewModel.deletePresets(at: offsets) },
                    onMove: { src, dst in viewModel.movePresets(from: src, to: dst) },
                    onShare: { code in
                        viewModel.sharePreset(code: code)
                    }
                )
                .transition(.asymmetric(
                    insertion: .scale(scale: 0.95).combined(with: .opacity),
                    removal: .opacity
                ))
            }
        }
        .animation(.easeInOut(duration: 0.2), value: viewModel.showPresetMenu)
    }
    
    var infoOverlay: some View {
        Group {
            if viewModel.showInfoView {
                Color.black.opacity(0.3)
                    .ignoresSafeArea()
                    .onTapGesture { viewModel.showInfoView = false }
                
                InfoView(isPresented: $viewModel.showInfoView)
                    .transition(.asymmetric(
                        insertion: .scale(scale: 0.95).combined(with: .opacity),
                        removal: .opacity
                    ))
                    .zIndex(2)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: viewModel.showInfoView)
    }
}
