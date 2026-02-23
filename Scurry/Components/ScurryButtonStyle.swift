import SwiftUI

struct ScurryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.8), value: configuration.isPressed)
    }
}

extension Button {
    func scurryStyle() -> some View {
        self.buttonStyle(ScurryButtonStyle())
    }
}
