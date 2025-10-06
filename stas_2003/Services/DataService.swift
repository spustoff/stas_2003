//
//  DataService.swift
//  TaskRoad Master
//
//  Created by Вячеслав on 10/6/25.
//

import Foundation
import Combine

class DataService: ObservableObject {
    static let shared = DataService()
    
    @Published var tasks: [TaskModel] = []
    @Published var projects: [ProjectModel] = []
    @Published var teams: [TeamModel] = []
    @Published var currentUser: UserModel?
    
    private let userDefaults = UserDefaults.standard
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    
    // Keys for UserDefaults
    private enum Keys {
        static let tasks = "saved_tasks"
        static let projects = "saved_projects"
        static let teams = "saved_teams"
        static let currentUser = "current_user"
        static let hasCompletedOnboarding = "has_completed_onboarding"
    }
    
    private init() {
        loadData()
        setupDateFormatters()
    }
    
    private func setupDateFormatters() {
        encoder.dateEncodingStrategy = .iso8601
        decoder.dateDecodingStrategy = .iso8601
    }
    
    // MARK: - Data Loading and Saving
    
    func loadData() {
        loadTasks()
        loadProjects()
        loadTeams()
        loadCurrentUser()
    }
    
    func saveAllData() {
        saveTasks()
        saveProjects()
        saveTeams()
        saveCurrentUser()
    }
    
    // MARK: - Task Management
    
    func loadTasks() {
        if let data = userDefaults.data(forKey: Keys.tasks),
           let decodedTasks = try? decoder.decode([TaskModel].self, from: data) {
            tasks = decodedTasks
        } else {
            tasks = createSampleTasks()
            saveTasks()
        }
    }
    
    func saveTasks() {
        if let encoded = try? encoder.encode(tasks) {
            userDefaults.set(encoded, forKey: Keys.tasks)
        }
    }
    
    func addTask(_ task: TaskModel) {
        tasks.append(task)
        saveTasks()
        updateProjectTaskCount(for: task.projectId)
    }
    
    func updateTask(_ task: TaskModel) {
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[index] = task
            saveTasks()
            updateProjectTaskCount(for: task.projectId)
        }
    }
    
    func deleteTask(_ task: TaskModel) {
        tasks.removeAll { $0.id == task.id }
        saveTasks()
        updateProjectTaskCount(for: task.projectId)
    }
    
    func completeTask(_ taskId: UUID) {
        if let index = tasks.firstIndex(where: { $0.id == taskId }) {
            tasks[index].complete()
            saveTasks()
            
            // Update user stats
            currentUser?.completeTask()
            currentUser?.addExperience(tasks[index].experiencePoints)
            saveCurrentUser()
            
            updateProjectTaskCount(for: tasks[index].projectId)
        }
    }
    
    // MARK: - Project Management
    
    func loadProjects() {
        if let data = userDefaults.data(forKey: Keys.projects),
           let decodedProjects = try? decoder.decode([ProjectModel].self, from: data) {
            projects = decodedProjects
        } else {
            projects = createSampleProjects()
            saveProjects()
        }
    }
    
    func saveProjects() {
        if let encoded = try? encoder.encode(projects) {
            userDefaults.set(encoded, forKey: Keys.projects)
        }
    }
    
    func addProject(_ project: ProjectModel) {
        projects.append(project)
        saveProjects()
    }
    
    func updateProject(_ project: ProjectModel) {
        if let index = projects.firstIndex(where: { $0.id == project.id }) {
            projects[index] = project
            saveProjects()
        }
    }
    
    func deleteProject(_ project: ProjectModel) {
        // Remove all tasks associated with this project
        tasks.removeAll { $0.projectId == project.id }
        saveTasks()
        
        // Remove the project
        projects.removeAll { $0.id == project.id }
        saveProjects()
    }
    
    private func updateProjectTaskCount(for projectId: UUID?) {
        guard let projectId = projectId,
              let index = projects.firstIndex(where: { $0.id == projectId }) else { return }
        
        let projectTasks = tasks.filter { $0.projectId == projectId }
        let completedTasks = projectTasks.filter { $0.isCompleted }.count
        
        projects[index].updateTaskCount(completed: completedTasks, total: projectTasks.count)
        saveProjects()
    }
    
    // MARK: - Team Management
    
    func loadTeams() {
        if let data = userDefaults.data(forKey: Keys.teams),
           let decodedTeams = try? decoder.decode([TeamModel].self, from: data) {
            teams = decodedTeams
        } else {
            teams = []
        }
    }
    
    func saveTeams() {
        if let encoded = try? encoder.encode(teams) {
            userDefaults.set(encoded, forKey: Keys.teams)
        }
    }
    
    func addTeam(_ team: TeamModel) {
        teams.append(team)
        saveTeams()
    }
    
    func updateTeam(_ team: TeamModel) {
        if let index = teams.firstIndex(where: { $0.id == team.id }) {
            teams[index] = team
            saveTeams()
        }
    }
    
    func deleteTeam(_ team: TeamModel) {
        teams.removeAll { $0.id == team.id }
        saveTeams()
    }
    
    // MARK: - User Management
    
    func loadCurrentUser() {
        if let data = userDefaults.data(forKey: Keys.currentUser),
           let decodedUser = try? decoder.decode(UserModel.self, from: data) {
            currentUser = decodedUser
        } else {
            currentUser = createDefaultUser()
            saveCurrentUser()
        }
    }
    
    func saveCurrentUser() {
        if let user = currentUser,
           let encoded = try? encoder.encode(user) {
            userDefaults.set(encoded, forKey: Keys.currentUser)
        }
    }
    
    func updateCurrentUser(_ user: UserModel) {
        currentUser = user
        saveCurrentUser()
    }
    
    // MARK: - Onboarding
    
    var hasCompletedOnboarding: Bool {
        get {
            userDefaults.bool(forKey: Keys.hasCompletedOnboarding)
        }
        set {
            userDefaults.set(newValue, forKey: Keys.hasCompletedOnboarding)
        }
    }
    
    // MARK: - Data Reset
    
    func resetAllData() {
        tasks = []
        projects = []
        teams = []
        currentUser = createDefaultUser()
        hasCompletedOnboarding = false
        
        userDefaults.removeObject(forKey: Keys.tasks)
        userDefaults.removeObject(forKey: Keys.projects)
        userDefaults.removeObject(forKey: Keys.teams)
        userDefaults.removeObject(forKey: Keys.currentUser)
        userDefaults.removeObject(forKey: Keys.hasCompletedOnboarding)
    }
    
    // MARK: - Sample Data Creation
    
    private func createDefaultUser() -> UserModel {
        return UserModel(
            name: "TaskMaster",
            email: "user@taskmaster.com",
            avatar: "person.circle.fill",
            role: .member
        )
    }
    
    private func createSampleTasks() -> [TaskModel] {
        let sampleTasks = [
            TaskModel(
                title: "Welcome to TaskRoad Master!",
                description: "Complete this task to earn your first achievement and start your productivity journey.",
                priority: .medium,
                category: .personal,
                dueDate: Calendar.current.date(byAdding: .day, value: 1, to: Date()),
                difficultyLevel: 1
            ),
            TaskModel(
                title: "Set up your first project",
                description: "Create a project to organize your tasks better and track progress over time.",
                priority: .high,
                category: .work,
                dueDate: Calendar.current.date(byAdding: .day, value: 2, to: Date()),
                difficultyLevel: 2
            ),
            TaskModel(
                title: "Explore team features",
                description: "Learn how to collaborate with team members and share projects.",
                priority: .low,
                category: .education,
                dueDate: Calendar.current.date(byAdding: .day, value: 7, to: Date()),
                difficultyLevel: 1
            )
        ]
        
        return sampleTasks
    }
    
    private func createSampleProjects() -> [ProjectModel] {
        let sampleProject = ProjectModel(
            name: "Getting Started with TaskRoad Master",
            description: "Learn the basics of task and project management with our gamified approach.",
            startDate: Date(),
            endDate: Calendar.current.date(byAdding: .month, value: 1, to: Date()),
            color: "#3cc45b",
            ownerId: currentUser?.id
        )
        
        return [sampleProject]
    }
    
    // MARK: - Utility Functions
    
    func getTasksForProject(_ projectId: UUID) -> [TaskModel] {
        return tasks.filter { $0.projectId == projectId }
    }
    
    func getCompletedTasksCount() -> Int {
        return tasks.filter { $0.isCompleted }.count
    }
    
    func getTotalTasksCount() -> Int {
        return tasks.count
    }
    
    func getTasksForToday() -> [TaskModel] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: today) ?? Date()
        
        return tasks.filter { task in
            guard let dueDate = task.dueDate else { return false }
            return dueDate >= today && dueDate < tomorrow
        }
    }
    
    func getOverdueTasks() -> [TaskModel] {
        let now = Date()
        return tasks.filter { task in
            guard let dueDate = task.dueDate else { return false }
            return dueDate < now && !task.isCompleted
        }
    }
    
    func getUpcomingTasks(days: Int = 7) -> [TaskModel] {
        let calendar = Calendar.current
        let now = Date()
        let futureDate = calendar.date(byAdding: .day, value: days, to: now) ?? Date()
        
        return tasks.filter { task in
            guard let dueDate = task.dueDate else { return false }
            return dueDate > now && dueDate <= futureDate && !task.isCompleted
        }
    }
}
