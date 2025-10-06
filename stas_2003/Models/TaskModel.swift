//
//  TaskModel.swift
//  TaskRoad Master
//
//  Created by Вячеслав on 10/6/25.
//

import Foundation

struct TaskModel: Identifiable, Codable, Hashable {
    var id = UUID()
    var title: String
    var description: String
    var isCompleted: Bool = false
    var priority: TaskPriority = .medium
    var category: TaskCategory = .work
    var dueDate: Date?
    var createdDate: Date = Date()
    var completedDate: Date?
    var projectId: UUID?
    var assignedUserId: UUID?
    var estimatedHours: Double?
    var actualHours: Double?
    var tags: [String] = []
    var subtasks: [SubTask] = []
    var attachments: [String] = []
    var progress: Double = 0.0 // 0.0 to 1.0
    
    // Gamification properties
    var experiencePoints: Int = 0
    var difficultyLevel: Int = 1 // 1-5
    var rewardPoints: Int = 0
    
    mutating func complete() {
        isCompleted = true
        completedDate = Date()
        progress = 1.0
        calculateRewardPoints()
    }
    
    mutating func updateProgress(_ newProgress: Double) {
        progress = min(max(newProgress, 0.0), 1.0)
        if progress >= 1.0 {
            complete()
        }
    }
    
    private mutating func calculateRewardPoints() {
        // Base points based on difficulty and completion
        let basePoints = difficultyLevel * 10
        
        // Bonus for early completion
        var bonusMultiplier = 1.0
        if let dueDate = dueDate, completedDate ?? Date() < dueDate {
            bonusMultiplier = 1.5
        }
        
        // Bonus for estimated vs actual time
        if let estimated = estimatedHours, let actual = actualHours, actual <= estimated {
            bonusMultiplier += 0.2
        }
        
        rewardPoints = Int(Double(basePoints) * bonusMultiplier)
        experiencePoints = rewardPoints
    }
}

struct SubTask: Identifiable, Codable, Hashable {
    var id = UUID()
    var title: String
    var isCompleted: Bool = false
    var createdDate: Date = Date()
}

enum TaskPriority: String, CaseIterable, Codable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"
    case urgent = "Urgent"
    
    var color: String {
        switch self {
        case .low: return "green"
        case .medium: return "yellow"
        case .high: return "orange"
        case .urgent: return "red"
        }
    }
    
    var sortOrder: Int {
        switch self {
        case .low: return 1
        case .medium: return 2
        case .high: return 3
        case .urgent: return 4
        }
    }
}

enum TaskCategory: String, CaseIterable, Codable {
    case work = "Work"
    case personal = "Personal"
    case education = "Education"
    case health = "Health"
    case finance = "Finance"
    case creative = "Creative"
    case social = "Social"
    case other = "Other"
    
    var icon: String {
        switch self {
        case .work: return "briefcase.fill"
        case .personal: return "person.fill"
        case .education: return "book.fill"
        case .health: return "heart.fill"
        case .finance: return "dollarsign.circle.fill"
        case .creative: return "paintbrush.fill"
        case .social: return "person.3.fill"
        case .other: return "folder.fill"
        }
    }
}
