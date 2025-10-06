//
//  ProjectModel.swift
//  TaskRoad Master
//
//  Created by Вячеслав on 10/6/25.
//

import Foundation

struct ProjectModel: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var description: String
    var startDate: Date
    var endDate: Date?
    var status: ProjectStatus = .active
    var color: String = "#3cc45b"
    var createdDate: Date = Date()
    var ownerId: UUID?
    var teamMembers: [UUID] = []
    var taskIds: [UUID] = []
    var milestones: [Milestone] = []
    var budget: Double?
    var spentBudget: Double = 0.0
    var tags: [String] = []
    var priority: TaskPriority = .medium
    
    // Progress tracking
    var completedTasks: Int = 0
    var totalTasks: Int = 0
    
    var progress: Double {
        guard totalTasks > 0 else { return 0.0 }
        return Double(completedTasks) / Double(totalTasks)
    }
    
    var isOverdue: Bool {
        guard let endDate = endDate else { return false }
        return Date() > endDate && status != .completed
    }
    
    var daysRemaining: Int {
        guard let endDate = endDate else { return 0 }
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: Date(), to: endDate)
        return components.day ?? 0
    }
    
    mutating func updateTaskCount(completed: Int, total: Int) {
        completedTasks = completed
        totalTasks = total
        
        if completed == total && total > 0 {
            status = .completed
        }
    }
    
    mutating func addMilestone(_ milestone: Milestone) {
        milestones.append(milestone)
        milestones.sort { $0.dueDate < $1.dueDate }
    }
}

struct Milestone: Identifiable, Codable, Hashable {
    var id = UUID()
    var title: String
    var description: String
    var dueDate: Date
    var isCompleted: Bool = false
    var completedDate: Date?
    var associatedTaskIds: [UUID] = []
    
    mutating func complete() {
        isCompleted = true
        completedDate = Date()
    }
}

enum ProjectStatus: String, CaseIterable, Codable {
    case planning = "Planning"
    case active = "Active"
    case onHold = "On Hold"
    case completed = "Completed"
    case cancelled = "Cancelled"
    
    var color: String {
        switch self {
        case .planning: return "blue"
        case .active: return "green"
        case .onHold: return "orange"
        case .completed: return "purple"
        case .cancelled: return "red"
        }
    }
    
    var icon: String {
        switch self {
        case .planning: return "lightbulb.fill"
        case .active: return "play.circle.fill"
        case .onHold: return "pause.circle.fill"
        case .completed: return "checkmark.circle.fill"
        case .cancelled: return "xmark.circle.fill"
        }
    }
}
