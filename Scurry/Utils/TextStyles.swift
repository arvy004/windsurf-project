import SwiftUI

extension View {
    func scurryTitle() -> some View {
        self.font(.largeTitle).fontWeight(.bold)
    }
    
    func scurrySection() -> some View {
        self.font(.title2).fontWeight(.semibold)
    }
    
    func scurryBody() -> some View {
        self.font(.body)
    }
    
    func scurryCaption() -> some View {
        self.font(.caption2)
    }
}

struct TextStyles {
    static let title = Font.largeTitle.weight(.bold)
    static let section = Font.title2.weight(.semibold)
    static let body = Font.body
    static let caption = Font.caption2
}
