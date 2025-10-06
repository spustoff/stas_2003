//
//  ProfileView.swift
//  TaskRoad Master
//
//  Created by Вячеслав on 10/6/25.
//

import SwiftUI

struct ProfileView: View {
    @StateObject private var authService = AuthService.shared
    @State private var showingSettings = false
    @State private var showingAchievements = false
    @State private var showingStats = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("BackgroundColor")
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Profile Header
                        ProfileHeaderView()
                        
                        // Level Progress
                        LevelProgressView()
                        
                        // Quick Stats
                        ProfileStatsView()
                        
                        // Recent Achievements
                        RecentAchievementsSection()
                        
                        // Menu Options
                        ProfileMenuView(
                            onSettings: { showingSettings = true },
                            onAchievements: { showingAchievements = true },
                            onStats: { showingStats = true }
                        )
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 20)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.large)
            .preferredColorScheme(.dark)
        }
        .sheet(isPresented: $showingSettings) {
            SettingsView()
        }
        .sheet(isPresented: $showingAchievements) {
            AchievementsView()
        }
        .sheet(isPresented: $showingStats) {
            StatsView()
        }
    }
}

struct ProfileHeaderView: View {
    @StateObject private var authService = AuthService.shared
    
    var body: some View {
        VStack(spacing: 16) {
            // Avatar
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [Color("ButtonColor"), Color("AccentGreen")]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 100, height: 100)
                
                Image(systemName: authService.currentUser?.avatar ?? "person.fill")
                    .font(.system(size: 50))
                    .foregroundColor(.white)
            }
            
            // User Info
            VStack(spacing: 8) {
                Text(authService.currentUser?.name ?? "TaskMaster")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Text(authService.currentUser?.email ?? "user@taskmaster.com")
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.8))
                
                // Role Badge
                if let role = authService.currentUser?.role {
                    Text(role.rawValue)
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(Color("AccentGreen").opacity(0.3))
                        .cornerRadius(8)
                }
            }
        }
        .padding(24)
        .background(Color.white.opacity(0.08))
        .cornerRadius(20)
    }
}

struct LevelProgressView: View {
    @StateObject private var authService = AuthService.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Level Progress")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            
            VStack(spacing: 12) {
                HStack {
                    HStack(spacing: 8) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 20))
                            .foregroundColor(Color("ButtonColor"))
                        
                        Text("Level \(authService.currentUser?.level ?? 1)")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                    }
                    
                    Spacer()
                    
                    Text("\(authService.currentUser?.experienceToNextLevel ?? 0) XP to next level")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.8))
                }
                
                ProgressView(value: authService.currentUser?.levelProgress ?? 0.0)
                    .progressViewStyle(LinearProgressViewStyle(tint: Color("ButtonColor")))
                    .scaleEffect(x: 1, y: 2, anchor: .center)
                
                HStack {
                    Text("\(authService.currentUser?.experiencePoints ?? 0) XP")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(Color("ButtonColor"))
                    
                    Spacer()
                    
                    if let currentStreak = authService.currentUser?.currentStreak, currentStreak > 0 {
                        HStack(spacing: 4) {
                            Image(systemName: "flame.fill")
                                .font(.system(size: 12))
                                .foregroundColor(.orange)
                            
                            Text("\(currentStreak) day streak")
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                .foregroundColor(.orange)
                        }
                    }
                }
            }
        }
        .padding(20)
        .background(Color.white.opacity(0.05))
        .cornerRadius(16)
    }
}

struct ProfileStatsView: View {
    @StateObject private var authService = AuthService.shared
    @StateObject private var dataService = DataService.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Quick Stats")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                ProfileStatCard(
                    title: "Tasks Completed",
                    value: "\(authService.currentUser?.totalTasksCompleted ?? 0)",
                    icon: "checkmark.circle.fill",
                    color: Color("AccentGreen")
                )
                
                ProfileStatCard(
                    title: "Projects Done",
                    value: "\(authService.currentUser?.totalProjectsCompleted ?? 0)",
                    icon: "folder.badge.checkmark",
                    color: Color("ButtonColor")
                )
                
                ProfileStatCard(
                    title: "Achievements",
                    value: "\(authService.currentUser?.achievements.count ?? 0)",
                    icon: "trophy.fill",
                    color: .orange
                )
                
                ProfileStatCard(
                    title: "Productivity",
                    value: "\(Int(authService.currentUser?.stats.productivityScore ?? 0))%",
                    icon: "chart.line.uptrend.xyaxis",
                    color: .purple
                )
            }
        }
        .padding(20)
        .background(Color.white.opacity(0.05))
        .cornerRadius(16)
    }
}

struct ProfileStatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(color)
            
            VStack(spacing: 4) {
                Text(value)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Text(title)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(Color.white.opacity(0.05))
        .cornerRadius(12)
    }
}

struct RecentAchievementsSection: View {
    @StateObject private var authService = AuthService.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Recent Achievements")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Spacer()
                
                Button("View All") {
                    // This would be handled by parent view
                }
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundColor(Color("ButtonColor"))
            }
            
            let recentAchievements = authService.currentUser?.achievements.suffix(3) ?? []
            
            if recentAchievements.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "star.circle")
                        .font(.system(size: 40))
                        .foregroundColor(.white.opacity(0.5))
                    
                    Text("No achievements yet")
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.7))
                    
                    Text("Complete tasks to earn your first achievement!")
                        .font(.system(size: 14, weight: .regular, design: .rounded))
                        .foregroundColor(.white.opacity(0.6))
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 32)
            } else {
                VStack(spacing: 8) {
                    ForEach(Array(recentAchievements), id: \.id) { achievement in
                        AchievementRowView(achievement: achievement)
                    }
                }
            }
        }
        .padding(20)
        .background(Color.white.opacity(0.05))
        .cornerRadius(16)
    }
}

struct ProfileMenuView: View {
    let onSettings: () -> Void
    let onAchievements: () -> Void
    let onStats: () -> Void
    
    var body: some View {
        VStack(spacing: 12) {
            
            ProfileMenuItem(
                title: "Achievements",
                icon: "trophy.fill",
                action: onAchievements
            )
            
            ProfileMenuItem(
                title: "Statistics",
                icon: "chart.bar.fill",
                action: onStats
            )
        }
        .padding(20)
        .background(Color.white.opacity(0.05))
        .cornerRadius(16)
    }
}

struct ProfileMenuItem: View {
    let title: String
    let icon: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(Color("ButtonColor"))
                    .frame(width: 24)
                
                Text(title)
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundColor(.white)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.5))
            }
            .padding(.vertical, 12)
        }
    }
}

struct SettingsView: View {
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var authService = AuthService.shared
    @State private var showingDeleteAlert = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("BackgroundColor")
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Profile Section
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Profile")
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                            
                            SettingsItem(
                                title: "User Info",
                                icon: "person.circle",
                                action: { /* Info only - no editing */ }
                            )
                            
                            SettingsItem(
                                title: "Notifications",
                                icon: "bell",
                                action: { /* Handle notifications */ }
                            )
                        }
                        
                        // App Settings
                        VStack(alignment: .leading, spacing: 16) {
                            Text("App Settings")
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                            
                            SettingsItem(
                                title: "Theme",
                                icon: "paintbrush",
                                action: { /* Handle theme */ }
                            )
                            
                            SettingsItem(
                                title: "Language",
                                icon: "globe",
                                action: { /* Handle language */ }
                            )
                            
                            SettingsItem(
                                title: "Backup & Sync",
                                icon: "icloud",
                                action: { /* Handle backup */ }
                            )
                        }
                        
                        // Support
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Support")
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                            
                            SettingsItem(
                                title: "Help & FAQ",
                                icon: "questionmark.circle",
                                action: { /* Handle help */ }
                            )
                            
                            SettingsItem(
                                title: "Contact Us",
                                icon: "envelope",
                                action: { /* Handle contact */ }
                            )
                            
                            SettingsItem(
                                title: "Privacy Policy",
                                icon: "hand.raised",
                                action: { /* Handle privacy */ }
                            )
                        }
                        
                        // Account Actions
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Account")
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                            
                            
                            Button(action: {
                                showingDeleteAlert = true
                            }) {
                                HStack(spacing: 16) {
                                    Image(systemName: "trash")
                                        .font(.system(size: 20))
                                        .foregroundColor(.red)
                                        .frame(width: 24)
                                    
                                    Text("Delete Account")
                                        .font(.system(size: 16, weight: .medium, design: .rounded))
                                        .foregroundColor(.red)
                                    
                                    Spacer()
                                }
                                .padding(.vertical, 12)
                            }
                        }
                        
                        // App Info
                        VStack(spacing: 8) {
                            Text("TaskRoad Master")
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                                .foregroundColor(.white.opacity(0.8))
                            
                            Text("Version 1.0.0")
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundColor(.white.opacity(0.6))
                        }
                        .padding(.top, 20)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .toolbar(content: {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        presentationMode.wrappedValue.dismiss()
                    }
                    .foregroundColor(.white)
                }
            })
            .preferredColorScheme(.dark)
        }
        .alert("Delete Account", isPresented: $showingDeleteAlert) {
            Button("Delete", role: .destructive) {
                authService.deleteAccount()
                presentationMode.wrappedValue.dismiss()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Are you sure you want to delete your account? This will permanently delete all your data including tasks, projects, and achievements. This action cannot be undone.")
        }
    }
}

struct SettingsItem: View {
    let title: String
    let icon: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(Color("ButtonColor"))
                    .frame(width: 24)
                
                Text(title)
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundColor(.white)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.5))
            }
            .padding(.vertical, 12)
        }
    }
}

struct AchievementsView: View {
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var authService = AuthService.shared
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("BackgroundColor")
                    .ignoresSafeArea()
                
                ScrollView {
                    LazyVStack(spacing: 16) {
                        ForEach(authService.currentUser?.achievements ?? [], id: \.id) { achievement in
                            AchievementCard(achievement: achievement)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                }
            }
            .navigationTitle("Achievements")
            .navigationBarTitleDisplayMode(.large)
            .toolbar(content: {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        presentationMode.wrappedValue.dismiss()
                    }
                    .foregroundColor(.white)
                }
            })
            .preferredColorScheme(.dark)
        }
    }
}

struct AchievementCard: View {
    let achievement: Achievement
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: achievement.icon)
                .font(.system(size: 32))
                .foregroundColor(Color("ButtonColor"))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(achievement.name)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Text(achievement.description)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.8))
                
                Text("Earned \(formatDate(achievement.earnedDate))")
                    .font(.system(size: 12, weight: .regular, design: .rounded))
                    .foregroundColor(.white.opacity(0.6))
            }
            
            Spacer()
            
            Text("+\(achievement.experienceReward) XP")
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundColor(Color("AccentGreen"))
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color("AccentGreen").opacity(0.2))
                .cornerRadius(6)
        }
        .padding(16)
        .background(Color.white.opacity(0.08))
        .cornerRadius(12)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        return formatter.string(from: date)
    }
}

struct StatsView: View {
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var authService = AuthService.shared
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("BackgroundColor")
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        Text("Detailed statistics coming soon!")
                            .font(.system(size: 18, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.8))
                            .multilineTextAlignment(.center)
                            .padding(40)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 20)
                }
            }
            .navigationTitle("Statistics")
            .navigationBarTitleDisplayMode(.large)
            .toolbar(content: {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        presentationMode.wrappedValue.dismiss()
                    }
                    .foregroundColor(.white)
                }
            })
            .preferredColorScheme(.dark)
        }
    }
}

#Preview {
    ProfileView()
}
