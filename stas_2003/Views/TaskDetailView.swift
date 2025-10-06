//
//  TaskDetailView.swift
//  TaskRoad Master
//
//  Created by Вячеслав on 10/6/25.
//

import SwiftUI

struct TaskDetailView: View {
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var taskViewModel = TaskViewModel()
    @State private var task: TaskModel
    @State private var showingEditView = false
    @State private var showingDeleteAlert = false
    
    init(task: TaskModel) {
        _task = State(initialValue: task)
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("BackgroundColor")
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header
                        TaskDetailHeaderView(task: $task)
                        
                        // Progress Section
                        if !task.isCompleted {
                            TaskProgressSection(task: $task)
                        }
                        
                        // Details Section
                        TaskDetailsSection(task: task)
                        
                        // Subtasks Section
                        if !task.subtasks.isEmpty {
                            SubtasksSection(task: $task)
                        }
                        
                        // Gamification Section
                        GamificationSection(task: task)
                        
                        // Action Buttons
                        TaskActionButtons(
                            task: $task,
                            onEdit: { showingEditView = true },
                            onDelete: { showingDeleteAlert = true }
                        )
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Task Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(content: {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") {
                        presentationMode.wrappedValue.dismiss()
                    }
                    .foregroundColor(.white)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Edit") {
                        showingEditView = true
                    }
                    .foregroundColor(Color("ButtonColor"))
                }
            })
            .preferredColorScheme(.dark)
        }
        .sheet(isPresented: $showingEditView) {
            EditTaskView(task: task) { updatedTask in
                task = updatedTask
                taskViewModel.updateTask(updatedTask)
            }
        }
        .alert("Delete Task", isPresented: $showingDeleteAlert) {
            Button("Delete", role: .destructive) {
                taskViewModel.deleteTask(task)
                presentationMode.wrappedValue.dismiss()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Are you sure you want to delete this task? This action cannot be undone.")
        }
    }
}

struct TaskDetailHeaderView: View {
    @Binding var task: TaskModel
    @StateObject private var dataService = DataService.shared
    
    var body: some View {
        VStack(spacing: 16) {
            // Completion Status
            HStack {
                Button(action: {
                    task.isCompleted.toggle()
                    if task.isCompleted {
                        task.complete()
                    } else {
                        task.completedDate = nil
                        task.progress = 0.0
                    }
                    dataService.updateTask(task)
                }) {
                    Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 40))
                        .foregroundColor(task.isCompleted ? Color("AccentGreen") : .white.opacity(0.6))
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text(task.title)
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .strikethrough(task.isCompleted)
                        .multilineTextAlignment(.leading)
                    
                    HStack(spacing: 16) {
                        // Category
                        HStack(spacing: 4) {
                            Image(systemName: task.category.icon)
                                .font(.system(size: 14))
                            Text(task.category.rawValue)
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                        }
                        .foregroundColor(Color("ButtonColor"))
                        
                        // Priority
                        HStack(spacing: 4) {
                            Circle()
                                .fill(priorityColor(task.priority))
                                .frame(width: 8, height: 8)
                            Text(task.priority.rawValue)
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                        }
                        .foregroundColor(.white.opacity(0.8))
                    }
                }
                
                Spacer()
            }
            
            // Description
            if !task.description.isEmpty {
                Text(task.description)
                    .font(.system(size: 16, weight: .regular, design: .rounded))
                    .foregroundColor(.white.opacity(0.9))
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(20)
        .background(Color.white.opacity(0.08))
        .cornerRadius(16)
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

struct TaskProgressSection: View {
    @Binding var task: TaskModel
    @StateObject private var dataService = DataService.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Progress")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            
            VStack(spacing: 12) {
                HStack {
                    Text("Completion")
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.8))
                    
                    Spacer()
                    
                    Text("\(Int(task.progress * 100))%")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundColor(Color("AccentGreen"))
                }
                
                ProgressView(value: task.progress)
                    .progressViewStyle(LinearProgressViewStyle(tint: Color("AccentGreen")))
                    .scaleEffect(x: 1, y: 2, anchor: .center)
                
                // Progress Buttons
                HStack(spacing: 12) {
                    ForEach([0.25, 0.5, 0.75, 1.0], id: \.self) { progress in
                        Button(action: {
                            task.updateProgress(progress)
                            dataService.updateTask(task)
                        }) {
                            Text("\(Int(progress * 100))%")
                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                                .foregroundColor(task.progress >= progress ? Color("BackgroundColor") : .white.opacity(0.8))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(task.progress >= progress ? Color("AccentGreen") : Color.white.opacity(0.2))
                                .cornerRadius(8)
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

struct TaskDetailsSection: View {
    let task: TaskModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Details")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            
            VStack(spacing: 12) {
                // Due Date
                if let dueDate = task.dueDate {
                    DetailRow(
                        icon: "calendar",
                        title: "Due Date",
                        value: formatDate(dueDate),
                        valueColor: isOverdue(dueDate) ? .red : .white.opacity(0.8)
                    )
                }
                
                // Created Date
                DetailRow(
                    icon: "clock",
                    title: "Created",
                    value: formatDate(task.createdDate),
                    valueColor: .white.opacity(0.8)
                )
                
                // Completed Date
                if let completedDate = task.completedDate {
                    DetailRow(
                        icon: "checkmark.circle",
                        title: "Completed",
                        value: formatDate(completedDate),
                        valueColor: Color("AccentGreen")
                    )
                }
                
                // Estimated Hours
                if let estimatedHours = task.estimatedHours {
                    DetailRow(
                        icon: "hourglass",
                        title: "Estimated Time",
                        value: "\(String(format: "%.1f", estimatedHours)) hours",
                        valueColor: .white.opacity(0.8)
                    )
                }
                
                // Actual Hours
                if let actualHours = task.actualHours {
                    DetailRow(
                        icon: "stopwatch",
                        title: "Actual Time",
                        value: "\(String(format: "%.1f", actualHours)) hours",
                        valueColor: .white.opacity(0.8)
                    )
                }
                
                // Tags
                if !task.tags.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: "tag")
                                .font(.system(size: 16))
                                .foregroundColor(Color("ButtonColor"))
                            
                            Text("Tags")
                                .font(.system(size: 16, weight: .medium, design: .rounded))
                                .foregroundColor(.white.opacity(0.8))
                        }
                        
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 80))], spacing: 8) {
                            ForEach(task.tags, id: \.self) { tag in
                                Text(tag)
                                    .font(.system(size: 12, weight: .medium, design: .rounded))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color("ButtonColor").opacity(0.3))
                                    .cornerRadius(6)
                            }
                        }
                    }
                }
            }
        }
        .padding(20)
        .background(Color.white.opacity(0.05))
        .cornerRadius(16)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    private func isOverdue(_ date: Date) -> Bool {
        return date < Date()
    }
}

struct DetailRow: View {
    let icon: String
    let title: String
    let value: String
    let valueColor: Color
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(Color("ButtonColor"))
                .frame(width: 20)
            
            Text(title)
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.8))
            
            Spacer()
            
            Text(value)
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundColor(valueColor)
        }
    }
}

struct SubtasksSection: View {
    @Binding var task: TaskModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Subtasks")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            
            VStack(spacing: 8) {
                ForEach(task.subtasks) { subtask in
                    HStack {
                        Button(action: {
                            if let index = task.subtasks.firstIndex(where: { $0.id == subtask.id }) {
                                task.subtasks[index].isCompleted.toggle()
                            }
                        }) {
                            Image(systemName: subtask.isCompleted ? "checkmark.circle.fill" : "circle")
                                .font(.system(size: 16))
                                .foregroundColor(subtask.isCompleted ? Color("AccentGreen") : .white.opacity(0.6))
                        }
                        
                        Text(subtask.title)
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.9))
                            .strikethrough(subtask.isCompleted)
                        
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(8)
                }
            }
        }
        .padding(20)
        .background(Color.white.opacity(0.05))
        .cornerRadius(16)
    }
}

struct GamificationSection: View {
    let task: TaskModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Rewards")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            
            HStack(spacing: 20) {
                // Difficulty Level
                VStack(spacing: 8) {
                    Text("Difficulty")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.8))
                    
                    HStack(spacing: 2) {
                        ForEach(1...5, id: \.self) { level in
                            Image(systemName: level <= task.difficultyLevel ? "star.fill" : "star")
                                .font(.system(size: 14))
                                .foregroundColor(Color("ButtonColor"))
                        }
                    }
                }
                
                Spacer()
                
                // Experience Points
                VStack(spacing: 8) {
                    Text("Experience")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.8))
                    
                    Text("+\(task.experiencePoints) XP")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(Color("AccentGreen"))
                }
                
                Spacer()
                
                // Reward Points
                VStack(spacing: 8) {
                    Text("Rewards")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.8))
                    
                    Text("+\(task.rewardPoints) pts")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(Color("ButtonColor"))
                }
            }
        }
        .padding(20)
        .background(Color.white.opacity(0.05))
        .cornerRadius(16)
    }
}

struct TaskActionButtons: View {
    @Binding var task: TaskModel
    let onEdit: () -> Void
    let onDelete: () -> Void
    
    var body: some View {
        VStack(spacing: 12) {
            // Primary Action Button
            Button(action: {
                task.isCompleted.toggle()
                if task.isCompleted {
                    task.complete()
                }
            }) {
                Text(task.isCompleted ? "Mark as Incomplete" : "Complete Task")
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(task.isCompleted ? Color.orange : Color("AccentGreen"))
                    .cornerRadius(12)
            }
            
            // Secondary Actions
            HStack(spacing: 12) {
                Button(action: onEdit) {
                    Text("Edit")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundColor(Color("ButtonColor"))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(8)
                }
                
                Button(action: onDelete) {
                    Text("Delete")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundColor(.red)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(8)
                }
            }
        }
    }
}

struct EditTaskView: View {
    @Environment(\.presentationMode) var presentationMode
    @State private var task: TaskModel
    let onSave: (TaskModel) -> Void
    
    init(task: TaskModel, onSave: @escaping (TaskModel) -> Void) {
        _task = State(initialValue: task)
        self.onSave = onSave
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("BackgroundColor")
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Title
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Task Title")
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                                .foregroundColor(.white)
                            
                            TextField("Enter task title", text: $task.title)
                                .textFieldStyle(CustomTextFieldStyle())
                        }
                        
                        // Description
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Description")
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                                .foregroundColor(.white)
                            
                            TextField("Enter task description", text: $task.description)
                                .textFieldStyle(CustomTextFieldStyle())
                        }
                        
                        // Save Button
                        Button(action: {
                            onSave(task)
                            presentationMode.wrappedValue.dismiss()
                        }) {
                            Text("Save Changes")
                                .font(.system(size: 18, weight: .semibold, design: .rounded))
                                .foregroundColor(Color("BackgroundColor"))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(Color("ButtonColor"))
                                .cornerRadius(12)
                        }
                        .disabled(task.title.isEmpty)
                        .opacity(task.title.isEmpty ? 0.6 : 1.0)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                }
            }
            .navigationTitle("Edit Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(content: {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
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
    TaskDetailView(task: TaskModel(
        title: "Sample Task",
        description: "This is a sample task for preview purposes",
        priority: .high,
        category: .work,
        dueDate: Date(),
        difficultyLevel: 3
    ))
}
