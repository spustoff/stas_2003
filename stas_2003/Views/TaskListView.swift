//
//  TaskListView.swift
//  TaskRoad Master
//
//  Created by Вячеслав on 10/6/25.
//

import SwiftUI

struct TaskListView: View {
    @StateObject private var taskViewModel = TaskViewModel()
    @State private var showingAddTask = false
    @State private var showingFilters = false
    @State private var selectedTask: TaskModel?
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("BackgroundColor")
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Search Bar
                    SearchBarView(text: $taskViewModel.searchText)
                        .padding(.horizontal, 16)
                        .padding(.top, 8)
                    
                    // Filter Bar
                    if taskViewModel.selectedCategory != nil || taskViewModel.selectedPriority != nil {
                        FilterChipsView(taskViewModel: taskViewModel)
                            .padding(.horizontal, 16)
                            .padding(.top, 8)
                    }
                    
                    // Task List
                    if taskViewModel.isLoading {
                        Spacer()
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: Color("ButtonColor")))
                            .scaleEffect(1.5)
                        Spacer()
                    } else if taskViewModel.filteredTasks.isEmpty {
                        EmptyTasksView(hasFilters: taskViewModel.selectedCategory != nil || taskViewModel.selectedPriority != nil || !taskViewModel.searchText.isEmpty)
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                ForEach(taskViewModel.filteredTasks) { task in
                                    TaskCardView(task: task) {
                                        selectedTask = task
                                    }
                                    .onTapGesture {
                                        selectedTask = task
                                    }
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.top, 16)
                            .padding(.bottom, 100) // Space for floating button
                        }
                    }
                }
                
                // Floating Add Button
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        
                        Button(action: {
                            showingAddTask = true
                        }) {
                            Image(systemName: "plus")
                                .font(.system(size: 24, weight: .semibold))
                                .foregroundColor(Color("BackgroundColor"))
                                .frame(width: 56, height: 56)
                                .background(Color("ButtonColor"))
                                .clipShape(Circle())
                                .shadow(color: Color("ButtonColor").opacity(0.3), radius: 10, x: 0, y: 5)
                        }
                        .padding(.trailing, 24)
                        .padding(.bottom, 100)
                    }
                }
            }
            .navigationTitle("Tasks")
            .navigationBarTitleDisplayMode(.large)
            .toolbar(content: {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingFilters = true
                    }) {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                            .foregroundColor(.white)
                    }
                }
            })
            .preferredColorScheme(.dark)
        }
        .sheet(isPresented: $showingAddTask) {
            AddTaskView()
        }
        .sheet(item: $selectedTask) { task in
            TaskDetailView(task: task)
        }
        .actionSheet(isPresented: $showingFilters) {
            ActionSheet(
                title: Text("Filter Tasks"),
                buttons: filterButtons()
            )
        }
    }
    
    private func filterButtons() -> [ActionSheet.Button] {
        var buttons: [ActionSheet.Button] = []
        
        // Category filters
        buttons.append(.default(Text("All Categories")) {
            taskViewModel.setCategory(nil)
        })
        
        for category in TaskCategory.allCases {
            buttons.append(.default(Text(category.rawValue)) {
                taskViewModel.setCategory(category)
            })
        }
        
        buttons.append(.default(Text("Show Completed")) {
            taskViewModel.showCompletedTasks.toggle()
        })
        
        buttons.append(.default(Text("Clear Filters")) {
            taskViewModel.clearFilters()
        })
        
        buttons.append(.cancel())
        
        return buttons
    }
}

struct SearchBarView: View {
    @Binding var text: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.white.opacity(0.6))
            
            TextField("Search tasks...", text: $text)
                .foregroundColor(.white)
                .font(.system(size: 16, weight: .medium, design: .rounded))
            
            if !text.isEmpty {
                Button(action: {
                    text = ""
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.white.opacity(0.6))
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.white.opacity(0.1))
        .cornerRadius(10)
    }
}

struct FilterChipsView: View {
    @ObservedObject var taskViewModel: TaskViewModel
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                if let category = taskViewModel.selectedCategory {
                    FilterChip(
                        title: category.rawValue,
                        icon: category.icon,
                        isSelected: true
                    ) {
                        taskViewModel.setCategory(nil)
                    }
                }
                
                if let priority = taskViewModel.selectedPriority {
                    FilterChip(
                        title: priority.rawValue,
                        icon: "exclamationmark.triangle",
                        isSelected: true
                    ) {
                        taskViewModel.setPriority(nil)
                    }
                }
            }
            .padding(.horizontal, 16)
        }
    }
}

struct FilterChip: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 12))
                
                Text(title)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                
                if isSelected {
                    Image(systemName: "xmark")
                        .font(.system(size: 10))
                }
            }
            .foregroundColor(isSelected ? Color("BackgroundColor") : .white)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(isSelected ? Color("ButtonColor") : Color.white.opacity(0.2))
            .cornerRadius(16)
        }
    }
}

struct TaskCardView: View {
    let task: TaskModel
    let onTap: () -> Void
    @StateObject private var dataService = DataService.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                // Completion Button
                Button(action: {
                    dataService.completeTask(task.id)
                }) {
                    Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 24))
                        .foregroundColor(task.isCompleted ? Color("AccentGreen") : .white.opacity(0.6))
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(task.title)
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                        .foregroundColor(.white)
                        .strikethrough(task.isCompleted)
                    
                    if !task.description.isEmpty {
                        Text(task.description)
                            .font(.system(size: 14, weight: .regular, design: .rounded))
                            .foregroundColor(.white.opacity(0.8))
                            .lineLimit(3)
                    }
                }
                
                Spacer()
                
                // Priority and Category
                VStack(spacing: 4) {
                    Image(systemName: task.category.icon)
                        .font(.system(size: 16))
                        .foregroundColor(Color("ButtonColor"))
                    
                    Circle()
                        .fill(priorityColor(task.priority))
                        .frame(width: 8, height: 8)
                }
            }
            
            // Progress Bar (if task has progress)
            if task.progress > 0 && !task.isCompleted {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("Progress")
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.7))
                        
                        Spacer()
                        
                        Text("\(Int(task.progress * 100))%")
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                            .foregroundColor(Color("AccentGreen"))
                    }
                    
                    ProgressView(value: task.progress)
                        .progressViewStyle(LinearProgressViewStyle(tint: Color("AccentGreen")))
                        .scaleEffect(x: 1, y: 1.5, anchor: .center)
                }
            }
            
            // Footer
            HStack {
                // Due Date
                if let dueDate = task.dueDate {
                    HStack(spacing: 4) {
                        Image(systemName: "calendar")
                            .font(.system(size: 12))
                        
                        Text(formatDate(dueDate))
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                    }
                    .foregroundColor(isOverdue(dueDate) ? .red : .white.opacity(0.7))
                }
                
                Spacer()
                
                // Difficulty Level
                HStack(spacing: 2) {
                    ForEach(1...5, id: \.self) { level in
                        Image(systemName: level <= task.difficultyLevel ? "star.fill" : "star")
                            .font(.system(size: 10))
                            .foregroundColor(Color("ButtonColor"))
                    }
                }
                
                // Experience Points
                if task.experiencePoints > 0 {
                    Text("+\(task.experiencePoints) XP")
                        .font(.system(size: 10, weight: .semibold, design: .rounded))
                        .foregroundColor(Color("AccentGreen"))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color("AccentGreen").opacity(0.2))
                        .cornerRadius(4)
                }
            }
        }
        .padding(16)
        .background(Color.white.opacity(0.08))
        .cornerRadius(12)
        .onTapGesture {
            onTap()
        }
    }
    
    private func priorityColor(_ priority: TaskPriority) -> Color {
        switch priority {
        case .low: return .green
        case .medium: return .yellow
        case .high: return .orange
        case .urgent: return .red
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        return formatter.string(from: date)
    }
    
    private func isOverdue(_ date: Date) -> Bool {
        return date < Date()
    }
}

struct EmptyTasksView: View {
    let hasFilters: Bool
    
    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            
            Image(systemName: hasFilters ? "line.3.horizontal.decrease.circle" : "checkmark.circle")
                .font(.system(size: 60))
                .foregroundColor(.white.opacity(0.5))
            
            VStack(spacing: 8) {
                Text(hasFilters ? "No matching tasks" : "No tasks yet")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Text(hasFilters ? "Try adjusting your filters" : "Create your first task to get started")
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
            }
            
            if hasFilters {
                Button("Clear Filters") {
                    // This would be handled by the parent view
                }
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundColor(Color("BackgroundColor"))
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(Color("ButtonColor"))
                .cornerRadius(8)
            }
            
            Spacer()
        }
        .padding(.horizontal, 32)
    }
}

#Preview {
    TaskListView()
}
