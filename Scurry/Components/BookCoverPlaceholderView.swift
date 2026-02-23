import SwiftUI

struct BookCoverPlaceholderView: View {
    let title: String
    let gradientColors: [String]
    
    var body: some View {
        ZStack {
            // Gradient background
            LinearGradient(
                colors: gradientColors.compactMap { Color(hex: $0) },
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            // Title overlay
            VStack {
                Spacer()
                Text(title)
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 8)
                    .padding(.bottom, 12)
            }
        }
        .cornerRadius(Spacing.secondaryRadius)
    }
}

struct BookCoverPlaceholderView_Previews: PreviewProvider {
    static var previews: some View {
        BookCoverPlaceholderView(
            title: "Night",
            gradientColors: ["#5A4DFF", "#2ED3FF"]
        )
        .frame(width: 120, height: 180)
    }
}
