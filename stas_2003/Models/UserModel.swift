//
//  UserModel.swift
//  TaskRoad Master
//
//  Created by Вячеслав on 10/6/25.
//

import Foundation

struct UserModel: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var email: String
    var avatar: String? // Base64 encoded image or system image name
    var joinDate: Date = Date()
    var lastActiveDate: Date = Date()
    var role: UserRole = .member
    var isOnline: Bool = false
    
    // Gamification properties
    var level: Int = 1
    var experiencePoints: Int = 0
    var totalTasksCompleted: Int = 0
    var totalProjectsCompleted: Int = 0
    var currentStreak: Int = 0 // Days of consecutive task completion
    var longestStreak: Int = 0
    var badges: [Badge] = []
    var achievements: [Achievement] = []
    var preferences: UserPreferences = UserPreferences()
    
    // Statistics
    var stats: UserStats = UserStats()
    
    var experienceToNextLevel: Int {
        let baseXP = 100
        let requiredXP = baseXP * level * level
        return requiredXP - experiencePoints
    }
    
    var levelProgress: Double {
        let baseXP = 100
        let currentLevelXP = baseXP * (level - 1) * (level - 1)
        let nextLevelXP = baseXP * level * level
        let progressXP = experiencePoints - currentLevelXP
        let totalXPForLevel = nextLevelXP - currentLevelXP
        
        guard totalXPForLevel > 0 else { return 0.0 }
        return Double(progressXP) / Double(totalXPForLevel)
    }
    
    mutating func addExperience(_ points: Int) {
        experiencePoints += points
        checkForLevelUp()
        updateStreak()
    }
    
    mutating func completeTask() {
        totalTasksCompleted += 1
        stats.tasksCompletedToday += 1
        stats.totalTasksCompleted += 1
        updateStreak()
        checkForAchievements()
    }
    
    mutating func completeProject() {
        totalProjectsCompleted += 1
        stats.projectsCompleted += 1
        checkForAchievements()
    }
    
    private mutating func checkForLevelUp() {
        let baseXP = 100
        let requiredXP = baseXP * level * level
        
        if experiencePoints >= requiredXP {
            level += 1
            // Award level up badge
            let levelBadge = Badge(
                name: "Level \(level) Master",
                description: "Reached level \(level)",
                icon: "star.fill",
                earnedDate: Date(),
                category: .level
            )
            badges.append(levelBadge)
        }
    }
    
    private mutating func updateStreak() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let lastActive = calendar.startOfDay(for: lastActiveDate)
        
        if calendar.dateComponents([.day], from: lastActive, to: today).day == 1 {
            currentStreak += 1
            if currentStreak > longestStreak {
                longestStreak = currentStreak
            }
        } else if !calendar.isDate(lastActive, inSameDayAs: today) {
            currentStreak = 1
        }
        
        lastActiveDate = Date()
    }
    
    private mutating func checkForAchievements() {
        // Check for various achievements
        if totalTasksCompleted == 10 && !hasAchievement("first_10_tasks") {
            let achievement = Achievement(
                id: "first_10_tasks",
                name: "Getting Started",
                description: "Complete your first 10 tasks",
                icon: "checkmark.circle.fill",
                earnedDate: Date(),
                experienceReward: 50
            )
            achievements.append(achievement)
            addExperience(50)
        }
        
        if currentStreak == 7 && !hasAchievement("week_streak") {
            let achievement = Achievement(
                id: "week_streak",
                name: "Week Warrior",
                description: "Complete tasks for 7 days in a row",
                icon: "flame.fill",
                earnedDate: Date(),
                experienceReward: 100
            )
            achievements.append(achievement)
            addExperience(100)
        }
    }
    
}

struct UserPreferences: Codable, Hashable {
    var notificationsEnabled: Bool = true
    var dailyReminderTime: Date = Calendar.current.date(from: DateComponents(hour: 9, minute: 0)) ?? Date()
    var theme: AppTheme = .system
    var language: String = "en"
    var soundEnabled: Bool = true
    var hapticFeedbackEnabled: Bool = true
    var showCompletedTasks: Bool = false
    var defaultTaskPriority: TaskPriority = .medium
    var weekStartsOn: Int = 2 // Monday = 2
}

struct UserStats: Codable, Hashable {
    var tasksCompletedToday: Int = 0
    var tasksCompletedThisWeek: Int = 0
    var tasksCompletedThisMonth: Int = 0
    var totalTasksCompleted: Int = 0
    var projectsCompleted: Int = 0
    var averageTaskCompletionTime: Double = 0.0 // in hours
    var productivityScore: Double = 0.0 // 0.0 to 100.0
    var favoriteCategory: TaskCategory = .work
    var mostProductiveHour: Int = 9 // 24-hour format
}

struct Badge: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var description: String
    var icon: String
    var earnedDate: Date
    var category: BadgeCategory
    var rarity: BadgeRarity = .common
}

struct Achievement: Identifiable, Codable, Hashable {
    let id: String // Unique identifier for achievement type
    var name: String
    var description: String
    var icon: String
    var earnedDate: Date
    var experienceReward: Int
    var isSecret: Bool = false
}

enum UserRole: String, CaseIterable, Codable {
    case member = "Member"
    case admin = "Admin"
    case owner = "Owner"
    case guest = "Guest"
}

enum AppTheme: String, CaseIterable, Codable {
    case light = "Light"
    case dark = "Dark"
    case system = "System"
}

enum BadgeCategory: String, CaseIterable, Codable {
    case task = "Task"
    case project = "Project"
    case streak = "Streak"
    case level = "Level"
    case special = "Special"
    case team = "Team"
}

enum BadgeRarity: String, CaseIterable, Codable {
    case common = "Common"
    case uncommon = "Uncommon"
    case rare = "Rare"
    case epic = "Epic"
    case legendary = "Legendary"
    
    var color: String {
        switch self {
        case .common: return "gray"
        case .uncommon: return "green"
        case .rare: return "blue"
        case .epic: return "purple"
        case .legendary: return "orange"
        }
    }
}
