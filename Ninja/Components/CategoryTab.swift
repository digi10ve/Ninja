import SwiftUI

/// A tab button for selecting filter categories in the retro interface.
struct CategoryTab: View {
    let title: String
    let category: FilterPreset.Category
    @Binding var selected: FilterPreset.Category
    
    var body: some View {
        Button(action: { selected = category }) {
            Text(title)
                .font(.custom("Helvetica Neue", size: 12))
                .fontWeight(.medium)
                .foregroundColor(selected == category ? .white : RetroTheme.text)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(selected == category ? Color.blue : RetroTheme.panel)
                .overlay(Rectangle().stroke(RetroTheme.border, lineWidth: 1))
        }
    }
}
