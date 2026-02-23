import SwiftUI

struct XPRingView: View {
    let progress: Double
    let totalXP: Int
    let level: Int
    
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    var body: some View {
        ZStack {
            // Background ring
            Circle()
                .stroke(ScurryColor.glass, lineWidth: 8)
                .frame(width: 80, height: 80)
            
            // Progress ring
            Circle()
                .trim(from: 0, to: reduceMotion ? progress : 0)
                .stroke(
                    ScurryColor.gradient,
                    style: StrokeStyle(lineWidth: 8, lineCap: .round)
                )
                .frame(width: 80, height: 80)
                .rotationEffect(.degrees(-90))
                .animation(
                    reduceMotion ? .none : .spring(response: 0.8, dampingFraction: 0.8),
                    value: progress
                )
            
            // Center content
            VStack(spacing: 2) {
                Text("\(level)")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                Text("LVL")
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.8))
            }
        }
        .accessibilityLabel("Level \(level), \(Int(progress * 100))% to next level")
    }
}

struct XPRingView_Previews: PreviewProvider {
    static var previews: some View {
        XPRingView(progress: 0.6, totalXP: 2850, level: 7)
            .background(ScurryColor.background)
    }
}
