import SwiftUI

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var authService: AuthService
    let onUpgrade: () -> Void
    
    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: Spacing.xl) {
                    // Hero Section
                    heroSection
                    
                    // Features List
                    featuresSection
                    
                    // Pricing
                    pricingSection
                    
                    // CTA Buttons
                    ctaButtons
                }
                .padding(Spacing.lg)
            }
            .background(
                LinearGradient(
                    colors: [ScurryColor.background, ScurryColor.primary.opacity(0.3)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .navigationTitle("Upgrade to Premium")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") {
                        dismiss()
                    }
                    .scurryStyle()
                }
            }
        }
    }
    
    private var heroSection: some View {
        VStack(spacing: Spacing.lg) {
            Image(systemName: "crown.fill")
                .font(.system(size: 64))
                .foregroundColor(ScurryColor.accent)
            
            VStack(spacing: Spacing.sm) {
                Text("Unlock Your Full Potential")
                    .scurryTitle()
                    .foregroundColor(.white)
                
                Text("Get unlimited access to all features and accelerate your learning journey")
                    .scurryBody()
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
            }
        }
    }
    
    private var featuresSection: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            Text("Premium Features")
                .scurrySection()
                .foregroundColor(.white)
            
            LazyVStack(spacing: Spacing.md) {
                FeatureRow(
                    icon: "book.fill",
                    title: "Unlimited Summaries",
                    description: "Access all book summaries without daily limits"
                )
                
                FeatureRow(
                    icon: "brain.head.profile",
                    title: "Advanced Analytics",
                    description: "Track your progress with detailed insights"
                )
                
                FeatureRow(
                    icon: "gamecontroller.fill",
                    title: "Exclusive Challenges",
                    description: "Unlock special game modes and competitions"
                )
                
                FeatureRow(
                    icon: "trophy.fill",
                    title: "Full Leaderboard Access",
                    description: "See complete rankings and compete globally"
                )
                
                FeatureRow(
                    icon: "flame.fill",
                    title: "Streak Protection",
                    description: "Never lose your reading streak again"
                )
            }
        }
    }
    
    private var pricingSection: some View {
        GlassCard {
            VStack(spacing: Spacing.md) {
                Text("Choose Your Plan")
                    .scurrySection()
                    .foregroundColor(.white)
                
                VStack(spacing: Spacing.sm) {
                    PricingOption(
                        title: "Monthly",
                        price: "$9.99",
                        period: "per month",
                        isPopular: false
                    )
                    
                    PricingOption(
                        title: "Annual",
                        price: "$59.99",
                        period: "per year",
                        isPopular: true
                    )
                }
            }
            .padding(Spacing.lg)
        }
    }
    
    private var ctaButtons: some View {
        VStack(spacing: Spacing.md) {
            Button("Start Free Trial") {
                upgradeToPremium()
            }
            .scurryStyle()
            .padding(.horizontal, Spacing.xl)
            .padding(.vertical, Spacing.md)
            .background(ScurryColor.gradient)
            .foregroundColor(.white)
            .cornerRadius(Spacing.secondaryRadius)
            
            Button("Restore Purchases") {
                // Restore logic
            }
            .scurryStyle()
            .foregroundColor(.white.opacity(0.6))
        }
    }
    
    private func upgradeToPremium() {
        Task {
            var profile = await authService.currentUserProfile()
            profile.isPremium = true
            await authService.updateProfile(profile)
            
            await MainActor.run {
                onUpgrade()
                dismiss()
            }
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: Spacing.md) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(ScurryColor.secondary)
                .frame(width: 32)
            
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(title)
                    .scurryBody()
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                
                Text(description)
                    .scurryCaption()
                    .foregroundColor(.white.opacity(0.8))
            }
            
            Spacer()
        }
    }
}

struct PricingOption: View {
    let title: String
    let price: String
    let period: String
    let isPopular: Bool
    
    var body: some View {
        GlassCard {
            HStack {
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Text(title)
                        .scurryBody()
                        .foregroundColor(.white)
                    
                    HStack(alignment: .firstTextBaseline, spacing: 2) {
                        Text(price)
                            .scurrySection()
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        
                        Text(period)
                            .scurryCaption()
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
                
                Spacer()
                
                if isPopular {
                    Text("BEST VALUE")
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundColor(ScurryColor.background)
                        .padding(.horizontal, Spacing.sm)
                        .padding(.vertical, 2)
                        .background(ScurryColor.accent)
                        .cornerRadius(4)
                }
            }
        }
    }
}

struct PaywallView_Previews: PreviewProvider {
    static var previews: some View {
        PaywallView {}
            .environmentObject(MockAuthService())
    }
}
