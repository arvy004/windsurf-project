import SwiftUI

struct GlassCard<Content: View>: View {
    let content: Content
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        content
            .background(
                RoundedRectangle(cornerRadius: Spacing.cardRadius)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: Spacing.cardRadius)
                            .stroke(ScurryColor.glassStroke, lineWidth: 1)
                    )
            )
    }
}

struct GlassCard_Previews: PreviewProvider {
    static var previews: some View {
        GlassCard {
            VStack {
                Text("Glass Card")
                    .scurryTitle()
                Text("This is a glass card with ultra thin material")
                    .scurryBody()
            }
            .padding()
        }
        .padding()
        .background(ScurryColor.background)
    }
}
