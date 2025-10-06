//
//  TeamModel.swift
//  TaskRoad Master
//
//  Created by Вячеслав on 10/6/25.
//

import Foundation

struct TeamModel: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var description: String
    var createdDate: Date = Date()
    var ownerId: UUID
    var members: [TeamMember] = []
    var projectIds: [UUID] = []
    var inviteCode: String = ""
    var isPublic: Bool = false
    var maxMembers: Int = 50
    var settings: TeamSettings = TeamSettings()
    
    // Team statistics
    var stats: TeamStats = TeamStats()
    
    var memberCount: Int {
        return members.count
    }
    
    var activeMembers: [TeamMember] {
        return members.filter { $0.status == .active }
    }
    
    mutating func addMember(_ user: UserModel, role: TeamRole = .member) {
        let member = TeamMember(
            userId: user.id,
            name: user.name,
            email: user.email,
            role: role,
            joinedDate: Date(),
            status: .active
        )
        members.append(member)
        generateNewInviteCode()
    }
    
    mutating func removeMember(_ userId: UUID) {
        members.removeAll { $0.userId == userId }
    }
    
    mutating func updateMemberRole(_ userId: UUID, newRole: TeamRole) {
        if let index = members.firstIndex(where: { $0.userId == userId }) {
            members[index].role = newRole
        }
    }
    
    mutating func generateNewInviteCode() {
        inviteCode = String(format: "%06d", Int.random(in: 100000...999999))
    }
    
    func canUserInvite(_ userId: UUID) -> Bool {
        guard let member = members.first(where: { $0.userId == userId }) else { return false }
        return member.role == .admin || member.role == .owner
    }
    
    func canUserManageProjects(_ userId: UUID) -> Bool {
        guard let member = members.first(where: { $0.userId == userId }) else { return false }
        return member.role == .admin || member.role == .owner || member.role == .projectManager
    }
}

struct TeamMember: Identifiable, Codable, Hashable {
    var id = UUID()
    var userId: UUID
    var name: String
    var email: String
    var role: TeamRole
    var joinedDate: Date
    var lastActiveDate: Date = Date()
    var status: MemberStatus = .active
    var avatar: String?
    
    // Performance metrics
    var tasksCompleted: Int = 0
    var projectsLed: Int = 0
    var teamContributions: Int = 0
}

struct TeamSettings: Codable, Hashable {
    var allowMemberInvites: Bool = true
    var requireApprovalForJoining: Bool = false
    var allowPublicProjects: Bool = true
    var defaultProjectVisibility: ProjectVisibility = .team
    var notificationSettings: TeamNotificationSettings = TeamNotificationSettings()
}

struct TeamNotificationSettings: Codable, Hashable {
    var newMemberJoined: Bool = true
    var projectUpdates: Bool = true
    var taskAssignments: Bool = true
    var deadlineReminders: Bool = true
    var achievementSharing: Bool = true
}

struct TeamStats: Codable, Hashable {
    var totalTasksCompleted: Int = 0
    var totalProjectsCompleted: Int = 0
    var averageTaskCompletionTime: Double = 0.0
    var teamProductivityScore: Double = 0.0
    var mostActiveDay: String = "Monday"
    var topPerformer: UUID?
    var collaborationScore: Double = 0.0 // Based on task sharing and communication
}

struct TeamMessage: Identifiable, Codable, Hashable {
    var id = UUID()
    var senderId: UUID
    var senderName: String
    var content: String
    var timestamp: Date = Date()
    var messageType: MessageType = .text
    var attachments: [String] = []
    var replyToId: UUID?
    var reactions: [MessageReaction] = []
    var isEdited: Bool = false
    var editedAt: Date?
}

struct MessageReaction: Identifiable, Codable, Hashable {
    var id = UUID()
    var emoji: String
    var userId: UUID
    var userName: String
    var timestamp: Date = Date()
}

enum TeamRole: String, CaseIterable, Codable {
    case owner = "Owner"
    case admin = "Admin"
    case projectManager = "Project Manager"
    case member = "Member"
    case guest = "Guest"
    
    var permissions: [TeamPermission] {
        switch self {
        case .owner:
            return TeamPermission.allCases
        case .admin:
            return [.inviteMembers, .removeMembers, .manageProjects, .editTeamSettings, .assignTasks, .viewAllProjects]
        case .projectManager:
            return [.manageProjects, .assignTasks, .viewAllProjects]
        case .member:
            return [.assignTasks, .viewTeamProjects]
        case .guest:
            return [.viewTeamProjects]
        }
    }
    
    var color: String {
        switch self {
        case .owner: return "purple"
        case .admin: return "red"
        case .projectManager: return "blue"
        case .member: return "green"
        case .guest: return "gray"
        }
    }
}

enum MemberStatus: String, CaseIterable, Codable {
    case active = "Active"
    case inactive = "Inactive"
    case pending = "Pending"
    case suspended = "Suspended"
}

enum ProjectVisibility: String, CaseIterable, Codable {
    case `private` = "Private"
    case team = "Team"
    case `public` = "Public"
}

enum MessageType: String, CaseIterable, Codable {
    case text = "Text"
    case image = "Image"
    case file = "File"
    case taskUpdate = "Task Update"
    case projectUpdate = "Project Update"
    case system = "System"
}

enum TeamPermission: String, CaseIterable, Codable {
    case inviteMembers = "Invite Members"
    case removeMembers = "Remove Members"
    case manageProjects = "Manage Projects"
    case editTeamSettings = "Edit Team Settings"
    case assignTasks = "Assign Tasks"
    case viewAllProjects = "View All Projects"
    case viewTeamProjects = "View Team Projects"
    case deleteTeam = "Delete Team"
}
