import SwiftUI

struct MarqueeView: View {
    let text: String
    
    var body: some View {
        HStack {
            Text(text)
                .font(.custom("Helvetica Neue", size: 10))
                .fontWeight(.medium)
                .foregroundColor(.green)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .padding(.horizontal, 10)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black)
    }
}
