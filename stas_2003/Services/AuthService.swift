//
//  AuthService.swift
//  TaskRoad Master
//
//  Created by Вячеслав on 10/6/25.
//

import Foundation
import Combine

class AuthService: ObservableObject {
    static let shared = AuthService()
    
    @Published var isAuthenticated = false
    @Published var currentUser: UserModel?
    
    private let dataService = DataService.shared
    private let userDefaults = UserDefaults.standard
    
    private enum Keys {
        static let isLoggedIn = "is_logged_in"
        static let userSession = "user_session"
    }
    
    private init() {
        checkAuthenticationStatus()
    }
    
    // MARK: - Authentication Status
    
    private func checkAuthenticationStatus() {
        isAuthenticated = userDefaults.bool(forKey: Keys.isLoggedIn)
        if isAuthenticated {
            currentUser = dataService.currentUser
        }
    }
    
    // MARK: - Automatic Authentication
    
    func authenticateAutomatically() {
        // Создаем пользователя по умолчанию если его нет
        if dataService.currentUser == nil {
            let defaultUser = UserModel(
                name: "TaskMaster",
                email: "user@taskmaster.com",
                avatar: "person.circle.fill",
                role: .member
            )
            dataService.updateCurrentUser(defaultUser)
        }
        
        currentUser = dataService.currentUser
        isAuthenticated = true
        userDefaults.set(true, forKey: Keys.isLoggedIn)
    }
    
    // MARK: - Sign Out
    
    func signOut() {
        currentUser = nil
        isAuthenticated = false
        userDefaults.set(false, forKey: Keys.isLoggedIn)
        userDefaults.removeObject(forKey: Keys.userSession)
    }
    
    // MARK: - Delete Account
    
    func deleteAccount() {
        // Reset all data
        dataService.resetAllData()
        
        // Clear authentication
        signOut()
        
        // Reset onboarding
        dataService.hasCompletedOnboarding = false
    }
    
    // MARK: - Update Profile
    
    func updateProfile(name: String? = nil, email: String? = nil, avatar: String? = nil) -> Bool {
        guard var user = currentUser else { return false }
        
        if let name = name, !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            user.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        
        if let email = email, isValidEmail(email) {
            user.email = email.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        }
        
        if let avatar = avatar {
            user.avatar = avatar
        }
        
        dataService.updateCurrentUser(user)
        currentUser = user
        
        return true
    }
    
    // MARK: - Default User Setup
    
    func continueAsGuest() {
        authenticateAutomatically()
    }
    
    // MARK: - Validation Helpers
    
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$"
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }
    
    func isValidName(_ name: String) -> Bool {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmedName.count >= 2 && trimmedName.count <= 50
    }
    
    // MARK: - User Statistics
    
    func updateUserStats() {
        guard var user = currentUser else { return }
        
        // Update daily stats
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        // Reset daily count if it's a new day
        if !calendar.isDate(user.lastActiveDate, inSameDayAs: Date()) {
            user.stats.tasksCompletedToday = 0
        }
        
        // Calculate weekly and monthly stats
        let weekAgo = calendar.date(byAdding: .weekOfYear, value: -1, to: Date()) ?? Date()
        let monthAgo = calendar.date(byAdding: .month, value: -1, to: Date()) ?? Date()
        
        let allTasks = dataService.tasks
        let completedTasks = allTasks.filter { $0.isCompleted }
        
        user.stats.tasksCompletedThisWeek = completedTasks.filter { task in
            guard let completedDate = task.completedDate else { return false }
            return completedDate >= weekAgo
        }.count
        
        user.stats.tasksCompletedThisMonth = completedTasks.filter { task in
            guard let completedDate = task.completedDate else { return false }
            return completedDate >= monthAgo
        }.count
        
        user.stats.totalTasksCompleted = completedTasks.count
        
        // Calculate productivity score (0-100)
        let totalTasks = allTasks.count
        let completionRate = totalTasks > 0 ? Double(completedTasks.count) / Double(totalTasks) : 0.0
        let streakBonus = min(Double(user.currentStreak) * 2.0, 20.0) // Max 20 points for streak
        user.stats.productivityScore = min((completionRate * 80.0) + streakBonus, 100.0)
        
        // Update most productive hour (simplified - would need more data in real app)
        user.stats.mostProductiveHour = 9 // Default to 9 AM
        
        // Update favorite category based on completed tasks
        let categoryCount = Dictionary(grouping: completedTasks) { $0.category }
            .mapValues { $0.count }
        
        if let favoriteCategory = categoryCount.max(by: { $0.value < $1.value })?.key {
            user.stats.favoriteCategory = favoriteCategory
        }
        
        dataService.updateCurrentUser(user)
        currentUser = user
    }
    
    // MARK: - Achievement System
    
    func checkAndAwardAchievements() {
        guard var user = currentUser else { return }
        
        let completedTasks = dataService.tasks.filter { $0.isCompleted }
        let completedProjects = dataService.projects.filter { $0.status == .completed }
        
        // First task achievement
        if completedTasks.count >= 1 && !user.hasAchievement("first_task") {
            let achievement = Achievement(
                id: "first_task",
                name: "First Steps",
                description: "Complete your first task",
                icon: "checkmark.circle.fill",
                earnedDate: Date(),
                experienceReward: 25
            )
            user.achievements.append(achievement)
            user.addExperience(25)
        }
        
        // Task milestone achievements
        let taskMilestones = [5, 10, 25, 50, 100]
        for milestone in taskMilestones {
            let achievementId = "tasks_\(milestone)"
            if completedTasks.count >= milestone && !user.hasAchievement(achievementId) {
                let achievement = Achievement(
                    id: achievementId,
                    name: "Task Master \(milestone)",
                    description: "Complete \(milestone) tasks",
                    icon: "star.fill",
                    earnedDate: Date(),
                    experienceReward: milestone * 2
                )
                user.achievements.append(achievement)
                user.addExperience(milestone * 2)
            }
        }
        
        // Project completion achievement
        if completedProjects.count >= 1 && !user.hasAchievement("first_project") {
            let achievement = Achievement(
                id: "first_project",
                name: "Project Pioneer",
                description: "Complete your first project",
                icon: "folder.badge.checkmark",
                earnedDate: Date(),
                experienceReward: 100
            )
            user.achievements.append(achievement)
            user.addExperience(100)
        }
        
        // Streak achievements
        let streakMilestones = [3, 7, 14, 30]
        for milestone in streakMilestones {
            let achievementId = "streak_\(milestone)"
            if user.currentStreak >= milestone && !user.hasAchievement(achievementId) {
                let achievement = Achievement(
                    id: achievementId,
                    name: "\(milestone) Day Streak",
                    description: "Complete tasks for \(milestone) days in a row",
                    icon: "flame.fill",
                    earnedDate: Date(),
                    experienceReward: milestone * 5
                )
                user.achievements.append(achievement)
                user.addExperience(milestone * 5)
            }
        }
        
        dataService.updateCurrentUser(user)
        currentUser = user
    }
}

// MARK: - UserModel Extension

extension UserModel {
    func hasAchievement(_ id: String) -> Bool {
        return achievements.contains { $0.id == id }
    }
}
