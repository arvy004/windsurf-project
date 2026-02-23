import SwiftUI

struct ConfettiView: View {
    @State private var particles: [ConfettiParticle] = []
    @State private var animationTrigger = false
    
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    var body: some View {
        ZStack {
            ForEach(particles) { particle in
                Circle()
                    .fill(particle.color)
                    .frame(width: particle.size, height: particle.size)
                    .position(particle.position)
                    .opacity(reduceMotion ? 0 : particle.opacity)
                    .animation(
                        reduceMotion ? .none : .easeOut(duration: particle.duration),
                        value: animationTrigger
                    )
            }
        }
        .onAppear {
            if !reduceMotion {
                generateParticles()
                animationTrigger.toggle()
            }
        }
    }
    
    private func generateParticles() {
        let colors: [Color] = [.red, .blue, .green, .yellow, .orange, .purple, .pink]
        
        particles = (0..<50).map { _ in
            ConfettiParticle(
                id: UUID(),
                color: colors.randomElement() ?? .blue,
                position: CGPoint(
                    x: Double.random(in: -100...400),
                    y: -50
                ),
                size: Double.random(in: 4...8),
                opacity: Double.random(in: 0.6...1.0),
                duration: Double.random(in: 2...4)
            )
        }
    }
}

struct ConfettiParticle: Identifiable {
    let id: UUID
    let color: Color
    let position: CGPoint
    let size: Double
    let opacity: Double
    let duration: Double
}

struct ConfettiView_Previews: PreviewProvider {
    static var previews: some View {
        ConfettiView()
            .frame(width: 300, height: 300)
            .background(ScurryColor.background)
    }
}
