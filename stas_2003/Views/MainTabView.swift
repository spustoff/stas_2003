//
//  MainTabView.swift
//  TaskRoad Master
//
//  Created by Вячеслав on 10/6/25.
//

import SwiftUI

struct MainTabView: View {
    @StateObject private var taskViewModel = TaskViewModel()
    @StateObject private var authService = AuthService.shared
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // Dashboard
            DashboardView()
                .tabItem {
                    Image(systemName: selectedTab == 0 ? "house.fill" : "house")
                    Text("Dashboard")
                }
                .tag(0)
            
            // Tasks
            TaskListView()
                .tabItem {
                    Image(systemName: selectedTab == 1 ? "checkmark.circle.fill" : "checkmark.circle")
                    Text("Tasks")
                }
                .tag(1)
            
            // Projects
            ProjectTimelineView()
                .tabItem {
                    Image(systemName: selectedTab == 2 ? "folder.fill" : "folder")
                    Text("Projects")
                }
                .tag(2)
            
            // Team
            TeamView()
                .tabItem {
                    Image(systemName: selectedTab == 3 ? "person.3.fill" : "person.3")
                    Text("Team")
                }
                .tag(3)
            
            // Profile
            ProfileView()
                .tabItem {
                    Image(systemName: selectedTab == 4 ? "person.crop.circle.fill" : "person.crop.circle")
                    Text("Profile")
                }
                .tag(4)
        }
        .accentColor(Color("ButtonColor"))
        .onAppear {
            setupTabBarAppearance()
        }
        .environmentObject(taskViewModel)
    }
    
    private func setupTabBarAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(Color("BackgroundColor"))
        
        // Selected item color
        appearance.stackedLayoutAppearance.selected.iconColor = UIColor(Color("ButtonColor"))
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [
            .foregroundColor: UIColor(Color("ButtonColor"))
        ]
        
        // Normal item color
        appearance.stackedLayoutAppearance.normal.iconColor = UIColor.white.withAlphaComponent(0.6)
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [
            .foregroundColor: UIColor.white.withAlphaComponent(0.6)
        ]
        
        UITabBar.appearance().standardAppearance = appearance
        if #available(iOS 15.0, *) {
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }
}

struct DashboardView: View {
    @StateObject private var dataService = DataService.shared
    @StateObject private var authService = AuthService.shared
    @EnvironmentObject var taskViewModel: TaskViewModel
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("BackgroundColor")
                    .ignoresSafeArea()
                
                ScrollView {
                    LazyVStack(spacing: 20) {
                        // Header
                        DashboardHeaderView()
                        
                        // Quick Stats
                        QuickStatsView()
                        
                        // Today's Tasks
                        TodayTasksView()
                        
                        // Recent Achievements
                        RecentAchievementsView()
                        
                        // Progress Overview
                        ProgressOverviewView()
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                }
            }
            .navigationTitle("Dashboard")
            .navigationBarTitleDisplayMode(.large)
            .preferredColorScheme(.dark)
        }
    }
}

struct DashboardHeaderView: View {
    @StateObject private var authService = AuthService.shared
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Welcome back,")
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.8))
                
                Text(authService.currentUser?.name ?? "TaskMaster")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }
            
            Spacer()
            
            // User Avatar and Level
            VStack(spacing: 4) {
                ZStack {
                    Circle()
                        .fill(Color("AccentGreen"))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: authService.currentUser?.avatar ?? "person.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.white)
                }
                
                Text("Lv. \(authService.currentUser?.level ?? 1)")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundColor(Color("ButtonColor"))
            }
        }
        .padding(.horizontal, 4)
    }
}

struct QuickStatsView: View {
    @StateObject private var dataService = DataService.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Stats")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            
            HStack(spacing: 12) {
                StatCardView(
                    title: "Total Tasks",
                    value: "\(dataService.getTotalTasksCount())",
                    icon: "checkmark.circle.fill",
                    color: Color("AccentGreen")
                )
                
                StatCardView(
                    title: "Completed",
                    value: "\(dataService.getCompletedTasksCount())",
                    icon: "checkmark.circle.fill",
                    color: Color("ButtonColor")
                )
                
                StatCardView(
                    title: "Today",
                    value: "\(dataService.getTasksForToday().count)",
                    icon: "calendar",
                    color: .orange
                )
            }
        }
    }
}

struct StatCardView: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            
            Text(title)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.7))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color.white.opacity(0.1))
        .cornerRadius(12)
    }
}

struct TodayTasksView: View {
    @StateObject private var dataService = DataService.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Today's Tasks")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Spacer()
                
                NavigationLink(destination: TaskListView()) {
                    Text("View All")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(Color("ButtonColor"))
                }
            }
            
            let todayTasks = dataService.getTasksForToday()
            
            if todayTasks.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "checkmark.circle")
                        .font(.system(size: 40))
                        .foregroundColor(.white.opacity(0.5))
                    
                    Text("No tasks for today")
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.7))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 32)
                .background(Color.white.opacity(0.05))
                .cornerRadius(12)
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(todayTasks.prefix(3)) { task in
                        TaskRowView(task: task)
                    }
                }
            }
        }
    }
}

struct TaskRowView: View {
    let task: TaskModel
    @StateObject private var dataService = DataService.shared
    
    var body: some View {
        HStack(spacing: 12) {
            // Completion Button
            Button(action: {
                dataService.completeTask(task.id)
            }) {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20))
                    .foregroundColor(task.isCompleted ? Color("AccentGreen") : .white.opacity(0.6))
            }
            
            // Task Info
            VStack(alignment: .leading, spacing: 4) {
                Text(task.title)
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundColor(.white)
                    .strikethrough(task.isCompleted)
                
                if !task.description.isEmpty {
                    Text(task.description)
                        .font(.system(size: 14, weight: .regular, design: .rounded))
                        .foregroundColor(.white.opacity(0.7))
                        .lineLimit(2)
                }
            }
            
            Spacer()
            
            // Priority Indicator
            Circle()
                .fill(priorityColor(task.priority))
                .frame(width: 8, height: 8)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.white.opacity(0.05))
        .cornerRadius(10)
    }
    
    private func priorityColor(_ priority: TaskPriority) -> Color {
        switch priority {
        case .low: return .green
        case .medium: return .yellow
        case .high: return .orange
        case .urgent: return .red
        }
    }
}

struct RecentAchievementsView: View {
    @StateObject private var authService = AuthService.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Achievements")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            
            let recentAchievements = authService.currentUser?.achievements.suffix(3) ?? []
            
            if recentAchievements.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "star")
                        .font(.system(size: 40))
                        .foregroundColor(.white.opacity(0.5))
                    
                    Text("Complete tasks to earn achievements")
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.7))
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 32)
                .background(Color.white.opacity(0.05))
                .cornerRadius(12)
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(Array(recentAchievements), id: \.id) { achievement in
                        AchievementRowView(achievement: achievement)
                    }
                }
            }
        }
    }
}

struct AchievementRowView: View {
    let achievement: Achievement
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: achievement.icon)
                .font(.system(size: 24))
                .foregroundColor(Color("ButtonColor"))
            
            VStack(alignment: .leading, spacing: 2) {
                Text(achievement.name)
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
                
                Text(achievement.description)
                    .font(.system(size: 14, weight: .regular, design: .rounded))
                    .foregroundColor(.white.opacity(0.7))
            }
            
            Spacer()
            
            Text("+\(achievement.experienceReward) XP")
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundColor(Color("AccentGreen"))
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color("AccentGreen").opacity(0.2))
                .cornerRadius(6)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.white.opacity(0.05))
        .cornerRadius(10)
    }
}

struct ProgressOverviewView: View {
    @StateObject private var authService = AuthService.shared
    @StateObject private var dataService = DataService.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Progress Overview")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            
            VStack(spacing: 16) {
                // Level Progress
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Level \(authService.currentUser?.level ?? 1)")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        Text("\(authService.currentUser?.experienceToNextLevel ?? 0) XP to next level")
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.7))
                    }
                    
                    ProgressView(value: authService.currentUser?.levelProgress ?? 0.0)
                        .progressViewStyle(LinearProgressViewStyle(tint: Color("ButtonColor")))
                        .scaleEffect(x: 1, y: 2, anchor: .center)
                }
                
                // Task Completion Rate
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Task Completion")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        let completionRate = dataService.getTotalTasksCount() > 0 ? 
                            Double(dataService.getCompletedTasksCount()) / Double(dataService.getTotalTasksCount()) : 0.0
                        
                        Text("\(Int(completionRate * 100))%")
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.7))
                    }
                    
                    let completionRate = dataService.getTotalTasksCount() > 0 ? 
                        Double(dataService.getCompletedTasksCount()) / Double(dataService.getTotalTasksCount()) : 0.0
                    
                    ProgressView(value: completionRate)
                        .progressViewStyle(LinearProgressViewStyle(tint: Color("AccentGreen")))
                        .scaleEffect(x: 1, y: 2, anchor: .center)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
            .background(Color.white.opacity(0.05))
            .cornerRadius(12)
        }
    }
}

#Preview {
    MainTabView()
}
