import SwiftUI

struct ShimmerOverlay: View {
    @State private var isAnimating = false
    
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    var body: some View {
        LinearGradient(
            colors: [
                Color.clear,
                Color.white.opacity(0.2),
                Color.clear
            ],
            startPoint: reduceMotion ? .leading : .leading,
            endPoint: reduceMotion ? .trailing : .trailing
        )
        .rotationEffect(.degrees(30))
        .offset(x: reduceMotion ? 0 : isAnimating ? 200 : -200)
        .animation(
            reduceMotion ? .none : .linear(duration: 2).repeatForever(autoreverses: false),
            value: isAnimating
        )
        .onAppear {
            if !reduceMotion {
                isAnimating = true
            }
        }
    }
}

struct ShimmerOverlay_Previews: PreviewProvider {
    static var previews: some View {
        Rectangle()
            .fill(ScurryColor.glass)
            .frame(width: 200, height: 100)
            .overlay(ShimmerOverlay())
            .cornerRadius(Spacing.cardRadius)
    }
}
