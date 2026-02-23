import SwiftUI

struct LeaderboardView: View {
    @StateObject private var viewModel = LeaderboardViewModel(leaderboardService: MockLeaderboardService())
    @EnvironmentObject private var authService: AuthService
    @State private var userProfile: UserProfile?
    @State private var showingPaywall = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Segmented Control
                segmentedControl
                
                // Leaderboard Content
                if viewModel.isLoading {
                    ProgressView()
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let error = viewModel.error {
                    Text(error)
                        .scurryBody()
                        .foregroundColor(.red)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    leaderboardList
                }
            }
            .background(ScurryColor.background)
            .navigationTitle("Leaderboard")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        viewModel.refreshLeaderboard()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .scurryStyle()
                }
            }
            .onAppear {
                loadUserProfile()
            }
            .sheet(isPresented: $showingPaywall) {
                PaywallView {
                    showingPaywall = false
                }
            }
        }
    }
    
    private var segmentedControl: some View {
        Picker("Leaderboard Type", selection: $viewModel.selectedType) {
            ForEach(LeaderboardViewModel.LeaderboardType.allCases, id: \.self) { type in
                Text(type.rawValue).tag(type)
            }
        }
        .pickerStyle(SegmentedPickerStyle())
        .padding(Spacing.lg)
        .background(ScurryColor.background)
    }
    
    private var leaderboardList: some View {
        List {
            ForEach(Array(viewModel.entries.enumerated()), id: \.element.id) { index, entry in
                LeaderboardRowView(
                    entry: entry,
                    isCurrentUser: entry.username == userProfile?.username,
                    isLocked: !isPremiumUser() && index >= 10
                )
                .listRowBackground(ScurryColor.background)
                .onTapGesture {
                    if !isPremiumUser() && index >= 10 {
                        showingPaywall = true
                    }
                }
            }
        }
        .listStyle(PlainListStyle())
    }
    
    private func loadUserProfile() {
        Task {
            userProfile = await authService.currentUserProfile()
        }
    }
    
    private func isPremiumUser() -> Bool {
        return userProfile?.isPremium ?? false
    }
}

struct LeaderboardRowView: View {
    let entry: LeaderboardEntry
    let isCurrentUser: Bool
    let isLocked: Bool
    
    var body: some View {
        HStack(spacing: Spacing.md) {
            // Rank
            rankBadge
            
            // Avatar
            avatarView
            
            // User Info
            userInfo
            
            Spacer()
            
            // XP
            xpInfo
        }
        .padding(.vertical, Spacing.sm)
        .background(
            isCurrentUser ?
            ScurryColor.glass.opacity(0.3) :
            Color.clear
        )
        .cornerRadius(Spacing.secondaryRadius)
        .overlay(
            Group {
                if isLocked {
                    LockedOverlay()
                }
            }
        )
    }
    
    private var rankBadge: View {
        ZStack {
            Circle()
                .fill(rankColor)
                .frame(width: 32, height: 32)
            
            Text("\(entry.rank)")
                .font(.caption)
                .fontWeight(.bold)
                .foregroundColor(.white)
        }
    }
    
    private var rankColor: Color {
        switch entry.rank {
        case 1: return .yellow
        case 2: return .gray
        case 3: return .orange
        default: return ScurryColor.glass
        }
    }
    
    private var avatarView: some View {
        Image(systemName: entry.avatarSymbol)
            .font(.system(size: 24))
            .foregroundColor(ScurryColor.secondary)
            .frame(width: 32, height: 32)
    }
    
    private var userInfo: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(entry.username)
                .scurryBody()
                .foregroundColor(.white)
            
            if isCurrentUser {
                Text("You")
                    .scurryCaption()
                    .foregroundColor(ScurryColor.accent)
            }
        }
    }
    
    private var xpInfo: some View {
        VStack(alignment: .trailing, spacing: 2) {
            Text("\(entry.totalXP)")
                .scurryBody()
                .fontWeight(.semibold)
                .foregroundColor(.white)
            
            Text("XP")
                .scurryCaption()
                .foregroundColor(.white.opacity(0.6))
        }
    }
}

struct LockedOverlay: View {
    var body: some View {
        ZStack {
            Color.black.opacity(0.6)
                .cornerRadius(Spacing.secondaryRadius)
            
            VStack(spacing: Spacing.xs) {
                Image(systemName: "lock.fill")
                    .foregroundColor(.white.opacity(0.8))
                
                Text("Premium")
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.8))
            }
        }
    }
}

struct LeaderboardView_Previews: PreviewProvider {
    static var previews: some View {
        LeaderboardView()
            .environmentObject(MockContentService())
            .environmentObject(MockXPService())
            .environmentObject(MockLeaderboardService())
            .environmentObject(MockAuthService())
    }
}
