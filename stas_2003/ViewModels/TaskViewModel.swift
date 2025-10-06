//
//  TaskViewModel.swift
//  TaskRoad Master
//
//  Created by Вячеслав on 10/6/25.
//

import Foundation
import Combine

class TaskViewModel: ObservableObject {
    @Published var tasks: [TaskModel] = []
    @Published var filteredTasks: [TaskModel] = []
    @Published var selectedTask: TaskModel?
    @Published var isLoading = false
    @Published var searchText = ""
    @Published var selectedCategory: TaskCategory?
    @Published var selectedPriority: TaskPriority?
    @Published var showCompletedTasks = false
    @Published var sortOption: TaskSortOption = .dueDate
    
    private let dataService = DataService.shared
    private let authService = AuthService.shared
    private var cancellables = Set<AnyCancellable>()
    
    enum TaskSortOption: String, CaseIterable {
        case dueDate = "Due Date"
        case priority = "Priority"
        case category = "Category"
        case title = "Title"
        case createdDate = "Created Date"
        
        var systemImage: String {
            switch self {
            case .dueDate: return "calendar"
            case .priority: return "exclamationmark.triangle"
            case .category: return "folder"
            case .title: return "textformat.abc"
            case .createdDate: return "clock"
            }
        }
    }
    
    init() {
        setupBindings()
        loadTasks()
    }
    
    private func setupBindings() {
        // Listen to data service changes
        dataService.$tasks
            .receive(on: DispatchQueue.main)
            .sink { [weak self] tasks in
                self?.tasks = tasks
                self?.applyFilters()
            }
            .store(in: &cancellables)
        
        // Listen to search and filter changes
        Publishers.CombineLatest4(
            $searchText,
            $selectedCategory,
            $selectedPriority,
            $showCompletedTasks
        )
        .debounce(for: .milliseconds(300), scheduler: DispatchQueue.main)
        .sink { [weak self] _, _, _, _ in
            self?.applyFilters()
        }
        .store(in: &cancellables)
        
        // Listen to sort option changes
        $sortOption
            .sink { [weak self] _ in
                self?.applyFilters()
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Data Loading
    
    func loadTasks() {
        isLoading = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
            self?.tasks = self?.dataService.tasks ?? []
            self?.applyFilters()
            self?.isLoading = false
        }
    }
    
    func refreshTasks() {
        dataService.loadTasks()
    }
    
    // MARK: - Task Management
    
    func addTask(_ task: TaskModel) {
        dataService.addTask(task)
        authService.updateUserStats()
    }
    
    func updateTask(_ task: TaskModel) {
        dataService.updateTask(task)
        if selectedTask?.id == task.id {
            selectedTask = task
        }
    }
    
    func deleteTask(_ task: TaskModel) {
        dataService.deleteTask(task)
        if selectedTask?.id == task.id {
            selectedTask = nil
        }
    }
    
    func completeTask(_ taskId: UUID) {
        dataService.completeTask(taskId)
        authService.updateUserStats()
        authService.checkAndAwardAchievements()
    }
    
    func toggleTaskCompletion(_ task: TaskModel) {
        var updatedTask = task
        updatedTask.isCompleted.toggle()
        
        if updatedTask.isCompleted {
            updatedTask.complete()
        } else {
            updatedTask.completedDate = nil
            updatedTask.progress = 0.0
        }
        
        updateTask(updatedTask)
        
        if updatedTask.isCompleted {
            authService.updateUserStats()
            authService.checkAndAwardAchievements()
        }
    }
    
    func updateTaskProgress(_ task: TaskModel, progress: Double) {
        var updatedTask = task
        updatedTask.updateProgress(progress)
        updateTask(updatedTask)
        
        if updatedTask.isCompleted {
            authService.updateUserStats()
            authService.checkAndAwardAchievements()
        }
    }
    
    // MARK: - Filtering and Sorting
    
    private func applyFilters() {
        var filtered = tasks
        
        // Apply completion filter
        if !showCompletedTasks {
            filtered = filtered.filter { !$0.isCompleted }
        }
        
        // Apply search filter
        if !searchText.isEmpty {
            filtered = filtered.filter { task in
                task.title.localizedCaseInsensitiveContains(searchText) ||
                task.description.localizedCaseInsensitiveContains(searchText) ||
                task.tags.contains { $0.localizedCaseInsensitiveContains(searchText) }
            }
        }
        
        // Apply category filter
        if let category = selectedCategory {
            filtered = filtered.filter { $0.category == category }
        }
        
        // Apply priority filter
        if let priority = selectedPriority {
            filtered = filtered.filter { $0.priority == priority }
        }
        
        // Apply sorting
        filtered = sortTasks(filtered)
        
        filteredTasks = filtered
    }
    
    private func sortTasks(_ tasks: [TaskModel]) -> [TaskModel] {
        switch sortOption {
        case .dueDate:
            return tasks.sorted { task1, task2 in
                // Tasks with due dates come first, then by date
                switch (task1.dueDate, task2.dueDate) {
                case (nil, nil): return task1.createdDate > task2.createdDate
                case (nil, _): return false
                case (_, nil): return true
                case (let date1?, let date2?): return date1 < date2
                }
            }
        case .priority:
            return tasks.sorted { $0.priority.sortOrder > $1.priority.sortOrder }
        case .category:
            return tasks.sorted { $0.category.rawValue < $1.category.rawValue }
        case .title:
            return tasks.sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        case .createdDate:
            return tasks.sorted { $0.createdDate > $1.createdDate }
        }
    }
    
    // MARK: - Filter Management
    
    func clearFilters() {
        searchText = ""
        selectedCategory = nil
        selectedPriority = nil
        showCompletedTasks = false
    }
    
    func setCategory(_ category: TaskCategory?) {
        selectedCategory = category
    }
    
    func setPriority(_ priority: TaskPriority?) {
        selectedPriority = priority
    }
    
    func setSortOption(_ option: TaskSortOption) {
        sortOption = option
    }
    
    // MARK: - Task Statistics
    
    var totalTasks: Int {
        tasks.count
    }
    
    var completedTasks: Int {
        tasks.filter { $0.isCompleted }.count
    }
    
    var pendingTasks: Int {
        tasks.filter { !$0.isCompleted }.count
    }
    
    var overdueTasks: Int {
        dataService.getOverdueTasks().count
    }
    
    var todayTasks: Int {
        dataService.getTasksForToday().count
    }
    
    var completionRate: Double {
        guard totalTasks > 0 else { return 0.0 }
        return Double(completedTasks) / Double(totalTasks)
    }
    
    // MARK: - Task Creation Helpers
    
    func createSampleTask() -> TaskModel {
        return TaskModel(
            title: "",
            description: "",
            priority: .medium,
            category: .work,
            dueDate: Calendar.current.date(byAdding: .day, value: 1, to: Date()),
            difficultyLevel: 1
        )
    }
    
    func duplicateTask(_ task: TaskModel) -> TaskModel {
        var newTask = task
        newTask.title = "\(task.title) (Copy)"
        newTask.isCompleted = false
        newTask.completedDate = nil
        newTask.progress = 0.0
        newTask.createdDate = Date()
        
        // Reset gamification properties
        newTask.experiencePoints = 0
        newTask.rewardPoints = 0
        
        return newTask
    }
    
    // MARK: - Bulk Operations
    
    func markAllAsCompleted() {
        let incompleteTasks = tasks.filter { !$0.isCompleted }
        for task in incompleteTasks {
            completeTask(task.id)
        }
    }
    
    func deleteCompletedTasks() {
        let completedTasks = tasks.filter { $0.isCompleted }
        for task in completedTasks {
            deleteTask(task)
        }
    }
    
    func getTasksByCategory() -> [TaskCategory: [TaskModel]] {
        return Dictionary(grouping: tasks) { $0.category }
    }
    
    func getTasksByPriority() -> [TaskPriority: [TaskModel]] {
        return Dictionary(grouping: tasks) { $0.priority }
    }
}
