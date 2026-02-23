import SwiftUI

struct ProfileView: View {
    @StateObject private var viewModel = ProfileViewModel(authService: MockAuthService())
    @State private var showingAvatarSelector = false
    @State private var showingPaywall = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: Spacing.lg) {
                    // Profile Header
                    profileHeader
                    
                    // Stats Overview
                    statsOverview
                    
                    // Badges Section
                    badgesSection
                    
                    // Recent Activity
                    recentActivitySection
                    
                    // Settings
                    settingsSection
                }
                .padding(Spacing.lg)
            }
            .background(ScurryColor.background)
            .navigationTitle("Profile")
            .sheet(isPresented: $showingAvatarSelector) {
                AvatarSelectorView(
                    selectedAvatar: viewModel.userProfile.avatarSymbol,
                    availableAvatars: viewModel.availableAvatars
                ) { newAvatar in
                    viewModel.updateAvatar(newAvatar)
                    showingAvatarSelector = false
                }
            }
            .sheet(isPresented: $showingPaywall) {
                PaywallView {
                    showingPaywall = false
                }
            }
        }
    }
    
    private var profileHeader: some View {
        GlassCard {
            VStack(spacing: Spacing.lg) {
                // Avatar
                Button {
                    showingAvatarSelector = true
                } label: {
                    Image(systemName: viewModel.userProfile.avatarSymbol)
                        .font(.system(size: 64))
                        .foregroundColor(ScurryColor.secondary)
                        .frame(width: 100, height: 100)
                        .background(ScurryColor.glass)
                        .clipShape(Circle())
                        .overlay(
                            Circle()
                                .stroke(ScurryColor.glassStroke, lineWidth: 2)
                        )
                }
                .scurryStyle()
                
                // Username and Level
                VStack(spacing: Spacing.sm) {
                    Text(viewModel.userProfile.username)
                        .scurryTitle()
                        .foregroundColor(.white)
                    
                    HStack {
                        Text("Level \(viewModel.userProfile.level)")
                            .scurryBody()
                            .fontWeight(.semibold)
                            .foregroundColor(ScurryColor.accent)
                        
                        Text("•")
                            .foregroundColor(.white.opacity(0.6))
                        
                        Text("\(viewModel.userProfile.totalXP) XP")
                            .scurryBody()
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
                
                // Premium Status
                HStack {
                    Image(systemName: viewModel.userProfile.isPremium ? "crown.fill" : "lock.fill")
                        .foregroundColor(viewModel.userProfile.isPremium ? ScurryColor.accent : .white.opacity(0.6))
                    
                    Text(viewModel.userProfile.isPremium ? "Premium Member" : "Free Member")
                        .scurryBody()
                        .foregroundColor(viewModel.userProfile.isPremium ? ScurryColor.accent : .white.opacity(0.8))
                    
                    if !viewModel.userProfile.isPremium {
                        Button("Upgrade") {
                            showingPaywall = true
                        }
                        .scurryStyle()
                        .padding(.horizontal, Spacing.md)
                        .padding(.vertical, 2)
                        .background(ScurryColor.accent)
                        .foregroundColor(ScurryColor.background)
                        .cornerRadius(4)
                    }
                }
            }
            .padding(Spacing.xl)
        }
    }
    
    private var statsOverview: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: Spacing.md) {
                Text("Statistics")
                    .scurrySection()
                    .foregroundColor(.white)
                
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: Spacing.md) {
                    StatItem(
                        icon: "book.fill",
                        value: "\(viewModel.userProfile.booksCompleted)",
                        label: "Books Completed"
                    )
                    
                    StatItem(
                        icon: "flame.fill",
                        value: "\(viewModel.userProfile.currentStreak)",
                        label: "Current Streak"
                    )
                    
                    StatItem(
                        icon: "percent",
                        value: String(format: "%.1f%%", viewModel.userProfile.averageQuizScore * 100),
                        label: "Avg Quiz Score"
                    )
                    
                    StatItem(
                        icon: "trophy.fill",
                        value: viewModel.userProfile.rankPosition != nil ? "#\(viewModel.userProfile.rankPosition!)" : "--",
                        label: "Global Rank"
                    )
                }
            }
            .padding(Spacing.lg)
        }
    }
    
    private var badgesSection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: Spacing.md) {
                Text("Badges")
                    .scurrySection()
                    .foregroundColor(.white)
                
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: Spacing.md) {
                    ForEach(viewModel.userProfile.badges) { badge in
                        BadgeView(badge: badge)
                    }
                }
            }
            .padding(Spacing.lg)
        }
    }
    
    private var recentActivitySection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: Spacing.md) {
                Text("Recent Activity")
                    .scurrySection()
                    .foregroundColor(.white)
                
                VStack(spacing: Spacing.sm) {
                    ActivityRow(
                        icon: "book.fill",
                        title: "Completed Night",
                        subtitle: "2 hours ago",
                        xp: "+40 XP"
                    )
                    
                    ActivityRow(
                        icon: "gamecontroller.fill",
                        title: "Played Memory Match",
                        subtitle: "Yesterday",
                        xp: "+85 XP"
                    )
                    
                    ActivityRow(
                        icon: "flame.fill",
                        title: "7 day streak",
                        subtitle: "2 days ago",
                        xp: "+25 XP"
                    )
                }
            }
            .padding(Spacing.lg)
        }
    }
    
    private var settingsSection: some View {
        GlassCard {
            VStack(spacing: 0) {
                SettingsRow(
                    icon: "person.crop.circle",
                    title: "Edit Profile",
                    action: {
                        // Edit profile
                    }
                )
                
                Divider()
                    .background(ScurryColor.glassStroke)
                
                SettingsRow(
                    icon: "bell.fill",
                    title: "Notifications",
                    action: {
                        // Notifications
                    }
                )
                
                Divider()
                    .background(ScurryColor.glassStroke)
                
                SettingsRow(
                    icon: "questionmark.circle.fill",
                    title: "Help & Support",
                    action: {
                        // Help
                    }
                )
            }
        }
    }
}

struct StatItem: View {
    let icon: String
    let value: String
    let label: String
    
    var body: some View {
        VStack(spacing: Spacing.sm) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(ScurryColor.secondary)
            
            Text(value)
                .scurrySection()
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            Text(label)
                .scurryCaption()
                .foregroundColor(.white.opacity(0.8))
                .multilineTextAlignment(.center)
        }
    }
}

struct BadgeView: View {
    let badge: Badge
    
    var body: some View {
        VStack(spacing: Spacing.sm) {
            ZStack {
                Circle()
                    .fill(badge.isUnlocked ? ScurryColor.accent : ScurryColor.glass)
                    .frame(width: 48, height: 48)
                
                Image(systemName: badge.symbol)
                    .font(.system(size: 20))
                    .foregroundColor(badge.isUnlocked ? ScurryColor.background : .white.opacity(0.6))
            }
            
            Text(badge.title)
                .font(.caption2)
                .foregroundColor(badge.isUnlocked ? .white : .white.opacity(0.6))
                .multilineTextAlignment(.center)
        }
    }
}

struct ActivityRow: View {
    let icon: String
    let title: String
    let subtitle: String
    let xp: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(ScurryColor.secondary)
                .frame(width: 32)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .scurryBody()
                    .foregroundColor(.white)
                
                Text(subtitle)
                    .scurryCaption()
                    .foregroundColor(.white.opacity(0.6))
            }
            
            Spacer()
            
            Text(xp)
                .scurryCaption()
                .fontWeight(.semibold)
                .foregroundColor(ScurryColor.accent)
        }
    }
}

struct SettingsRow: View {
    let icon: String
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(ScurryColor.secondary)
                    .frame(width: 32)
                
                Text(title)
                    .scurryBody()
                    .foregroundColor(.white)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.4))
            }
            .padding(.vertical, Spacing.md)
        }
        .scurryStyle()
    }
}

struct AvatarSelectorView: View {
    let selectedAvatar: String
    let availableAvatars: [String]
    let onAvatarSelected: (String) -> Void
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible()),
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: Spacing.md) {
                    ForEach(availableAvatars, id: \.self) { avatar in
                        Button {
                            onAvatarSelected(avatar)
                        } label: {
                            Image(systemName: avatar)
                                .font(.system(size: 32))
                                .foregroundColor(avatar == selectedAvatar ? ScurryColor.accent : .white)
                                .frame(width: 60, height: 60)
                                .background(
                                    avatar == selectedAvatar ?
                                    ScurryColor.glass.opacity(0.3) :
                                    ScurryColor.glass
                                )
                                .clipShape(Circle())
                                .overlay(
                                    Circle()
                                        .stroke(avatar == selectedAvatar ? ScurryColor.accent : ScurryColor.glassStroke, lineWidth: 2)
                                )
                        }
                        .scurryStyle()
                    }
                }
                .padding(Spacing.lg)
            }
            .background(ScurryColor.background)
            .navigationTitle("Choose Avatar")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .scurryStyle()
                }
            }
        }
    }
}

struct ProfileView_Previews: PreviewProvider {
    static var previews: some View {
        ProfileView()
            .environmentObject(MockContentService())
            .environmentObject(MockXPService())
            .environmentObject(MockLeaderboardService())
            .environmentObject(MockAuthService())
    }
}
