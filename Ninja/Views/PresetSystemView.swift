import SwiftUI

/// A window-like component for managing saved presets.
struct PresetSystemView: View {
    @Binding var isPresented: Bool
    @State private var localStatus: String = "READY"
    @State private var thumbnailCache: [String: UIImage] = [:]
    
    let savedPresets: [SavedPreset]
    @Binding var currentCode: String
    let inputImage: UIImage?
    let currentPreset: FilterPreset
    let adjustments: AdjustmentValues
    
    struct AdjustmentValues {
        let glow: Float
        let grain: Float
        let warmth: Float
    }
    
    let onSave: () -> Void
    let onLoad: (String) -> Void
    let onDelete: (IndexSet) -> Void
    let onMove: (IndexSet, Int) -> Void
    let onShare: (String) -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            titleBar
            
            VStack(spacing: 0) {
                codeArea
                presetsList
                statusBar
            }
        }
        .frame(width: 330, height: 480)
        .background(RetroTheme.panel)
        .border(Color.white.opacity(0.5), width: 1)
        .border(RetroTheme.border, width: 2)
        .shadow(color: Color.black.opacity(0.15), radius: 8, x: 4, y: 4)
    }
}

// MARK: - Subviews

private extension PresetSystemView {
    
    var titleBar: some View {
        HStack(spacing: 6) {
            Image(systemName: "cpu")
                .font(.system(size: 10))
                .foregroundColor(.white)
            
            Text("PRESET MANAGER")
                .font(.custom("Helvetica Neue", size: 10))
                .fontWeight(.semibold)
                .foregroundColor(.white)
            
            dragHandlePattern
            
            Spacer()
            
            Button(action: { isPresented = false }) {
                Text("✕")
                    .font(.custom("Helvetica Neue", size: 14))
                    .fontWeight(.medium)
                    .foregroundColor(RetroTheme.text)
                    .frame(width: 18, height: 18)
                    .background(RetroTheme.panel)
                    .border(RetroTheme.border, width: 1)
            }
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 4)
        .background(LinearGradient(
            gradient: Gradient(colors: [Color.blue, Color.blue.opacity(0.7)]), 
            startPoint: .top, 
            endPoint: .bottom
        ))
    }
    
    var dragHandlePattern: some View {
        HStack(spacing: 2) {
            ForEach(0..<8) { _ in
                Rectangle()
                    .fill(Color.white.opacity(0.3))
                    .frame(width: 1, height: 12)
            }
        }
        .padding(.horizontal, 4)
    }
    
    var codeArea: some View {
        VStack(spacing: 8) {
            HStack {
                Text("CURRENT CODE:")
                    .font(.custom("Helvetica Neue", size: 9))
                    .fontWeight(.medium)
                    .foregroundColor(.gray)
                Spacer()
                Text("\(savedPresets.count)/64")
                    .font(.custom("JetBrainsMono-Regular", size: 9))
                    .foregroundColor(.blue)
            }
            .padding(.horizontal, 12)
            .padding(.top, 12)
            
            HStack(spacing: 8) {
                TextField("CODE", text: $currentCode)
                    .font(.custom("JetBrainsMono-Regular", size: 28))
                    .fontWeight(.bold)
                    .foregroundColor(RetroTheme.accentBlue)
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.5)
                    .padding(.vertical, 8)
                    .background(RetroTheme.background)
                    .border(RetroTheme.border, width: 1)
                    .onChange(of: currentCode) { _, newValue in
                        // Enforce lowercase and max length 4
                        let filtered = newValue.lowercased()
                        if filtered.count > 4 {
                            currentCode = String(filtered.prefix(4))
                        } else {
                            currentCode = filtered
                        }
                        
                        if currentCode.count == 4 {
                            onLoad(currentCode)
                        }
                    }
                
                Button(action: onSave) {
                    VStack(spacing: 2) {
                        Image(systemName: "arrow.down.square.fill")
                            .font(.system(size: 14))
                        Text("SAVE")
                            .font(.custom("Helvetica Neue", size: 8))
                            .fontWeight(.medium)
                    }
                    .foregroundColor(.white)
                    .frame(width: 70, height: 54)
                    .background(Color.blue)
                    .border(RetroTheme.border, width: 1)
                }
            }
            .padding(.horizontal, 12)
        }
        .background(RetroTheme.panel)
        .overlay(Rectangle().frame(height: 1).foregroundColor(RetroTheme.border), alignment: .bottom)
    }
    
    var presetsList: some View {
        ZStack {
            RetroTheme.panel
            
            if savedPresets.isEmpty {
                emptyListPrompt
            } else {
                List {
                    ForEach(savedPresets) { preset in
                        presetRow(preset)
                    }
                    .onMove(perform: onMove)
                }
                .listStyle(PlainListStyle())
            }
        }
    }
    
    func presetRow(_ preset: SavedPreset) -> some View {
        HStack(spacing: 8) {
            // No Thumbnail, just code
            Text(preset.code.prefix(4))
                .font(.custom("JetBrainsMono-Regular", size: 14))
                .fontWeight(.bold)
                .foregroundColor(currentCode == preset.code ? RetroTheme.accentBlue : RetroTheme.text)
                .frame(width: 60, alignment: .leading)
            
            // Metadata
            VStack(alignment: .leading, spacing: 2) {
                Text(formatDate(preset.createdAt))
                    .font(.custom("Helvetica Neue", size: 10))
                    .foregroundColor(RetroTheme.text.opacity(0.6))
            }
            
            Spacer()
            
            // Share Button
            Button(action: { onShare(preset.code) }) {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
            }
            .buttonStyle(PlainButtonStyle())
            .padding(.trailing, 8)
            
            // Custom Delete Button
            Button(action: { 
                if let index = savedPresets.firstIndex(where: { $0.id == preset.id }) {
                    onDelete(IndexSet(integer: index))
                }
            }) {
                Text("DEL")
                    .font(.custom("Helvetica Neue", size: 9))
                    .fontWeight(.bold)
                    .foregroundColor(RetroTheme.text)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 4)
                    .background(RetroTheme.panel)
                    .border(RetroTheme.border, width: 1)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .listRowInsets(EdgeInsets(top: 8, leading: 12, bottom: 8, trailing: 12))
        .listRowBackground(currentCode == preset.code ? RetroTheme.accentBlue.opacity(0.2) : Color.clear)
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.1)) {
                currentCode = preset.code
                onLoad(preset.code)
                localStatus = "LOADED: \(preset.code)"
            }
        }
    }
    
    private func thumbnailForPreset(_ preset: SavedPreset) -> UIImage? {
        return thumbnailCache[preset.code]
    }
    
    private func generateThumbnailForPreset(_ preset: SavedPreset) {
        // Thumbnail generation removed mostly, but method kept if needed for cache or just comment out
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM/dd"
        return formatter.string(from: date)
    }
    
    var emptyListPrompt: some View {
        VStack(spacing: 8) {
            Text("LIST EMPTY")
                .font(.custom("JetBrainsMono-Regular", size: 10))
                .foregroundColor(.gray)
            Text("PRESS SAVE TO ADD PRESET")
                .font(.custom("Helvetica Neue", size: 8))
                .fontWeight(.light)
                .foregroundColor(.gray.opacity(0.6))
        }
    }
    
    var statusBar: some View {
        HStack {
            Image(systemName: "antenna.radiowaves.left.and.right")
                .font(.system(size: 8))
                .foregroundColor(.blue)
            Text(localStatus.uppercased())
                .font(.custom("JetBrainsMono-Regular", size: 9))
                .fontWeight(.bold)
                .foregroundColor(.blue)
                .lineLimit(1)
            Spacer()
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(RetroTheme.panel)
        .overlay(Rectangle().frame(height: 1).foregroundColor(RetroTheme.border), alignment: .top)
    }
}
