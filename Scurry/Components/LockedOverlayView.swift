import SwiftUI

struct LockedOverlayView: View {
    let title: String
    let description: String
    let onUpgrade: () -> Void
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.8)
                .ignoresSafeArea()
            
            GlassCard {
                VStack(spacing: Spacing.lg) {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 48))
                        .foregroundColor(ScurryColor.secondary)
                    
                    Text(title)
                        .scurrySection()
                        .multilineTextAlignment(.center)
                    
                    Text(description)
                        .scurryBody()
                        .multilineTextAlignment(.center)
                        .foregroundColor(.white.opacity(0.8))
                    
                    Button("Upgrade to Premium") {
                        onUpgrade()
                    }
                    .scurryStyle()
                    .padding(.horizontal, Spacing.lg)
                    .padding(.vertical, Spacing.md)
                    .background(ScurryColor.gradient)
                    .foregroundColor(.white)
                    .cornerRadius(Spacing.secondaryRadius)
                    
                    Button("Maybe Later") {
                        // Dismiss
                    }
                    .scurryStyle()
                    .foregroundColor(.white.opacity(0.6))
                }
                .padding(Spacing.xl)
            }
            .padding(Spacing.lg)
        }
    }
}

struct LockedOverlayView_Previews: PreviewProvider {
    static var previews: some View {
        LockedOverlayView(
            title: "Premium Feature",
            description: "Unlock unlimited summaries and exclusive content with Scurry Premium.",
            onUpgrade: {}
        )
    }
}
