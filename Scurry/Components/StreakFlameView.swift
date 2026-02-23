import SwiftUI

struct StreakFlameView: View {
    let streak: Int
    
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "flame.fill")
                .foregroundColor(ScurryColor.accent)
                .scaleEffect(reduceMotion ? 1.0 : 1.2)
                .animation(
                    reduceMotion ? .none : .spring(response: 1.0, dampingFraction: 0.5).repeatForever(autoreverses: true),
                    value: streak
                )
            
            Text("\(streak)")
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(.white)
        }
        .accessibilityLabel("\(streak) day streak")
    }
}

struct StreakFlameView_Previews: PreviewProvider {
    static var previews: some View {
        StreakFlameView(streak: 7)
            .background(ScurryColor.background)
    }
}
