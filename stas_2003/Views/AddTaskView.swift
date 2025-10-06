//
//  AddTaskView.swift
//  TaskRoad Master
//
//  Created by Вячеслав on 10/6/25.
//

import SwiftUI

struct AddTaskView: View {
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var taskViewModel = TaskViewModel()
    @StateObject private var dataService = DataService.shared
    
    @State private var title = ""
    @State private var description = ""
    @State private var selectedCategory = TaskCategory.work
    @State private var selectedPriority = TaskPriority.medium
    @State private var dueDate = Date()
    @State private var hasDueDate = false
    @State private var difficultyLevel = 1
    @State private var estimatedHours: Double = 1.0
    @State private var tags = ""
    @State private var selectedProjectId: UUID?
    
    @State private var showingDatePicker = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("BackgroundColor")
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header
                        VStack(spacing: 16) {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 50))
                                .foregroundColor(Color("ButtonColor"))
                            
                            Text("Create New Task")
                                .font(.system(size: 24, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                        }
                        .padding(.top, 20)
                        
                        // Form
                        VStack(spacing: 20) {
                            // Title
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Task Title")
                                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                                    .foregroundColor(.white)
                                
                                TextField("Enter task title", text: $title)
                                    .textFieldStyle(CustomTextFieldStyle())
                            }
                            
                            // Description
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Description")
                                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                                    .foregroundColor(.white)
                                
                                TextField("Enter task description", text: $description)
                                    .textFieldStyle(CustomTextFieldStyle())
                            }
                            
                            // Category and Priority
                            HStack(spacing: 16) {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Category")
                                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                                        .foregroundColor(.white)
                                    
                                    Menu {
                                        ForEach(TaskCategory.allCases, id: \.self) { category in
                                            Button(action: {
                                                selectedCategory = category
                                            }) {
                                                HStack {
                                                    Image(systemName: category.icon)
                                                    Text(category.rawValue)
                                                }
                                            }
                                        }
                                    } label: {
                                        HStack {
                                            Image(systemName: selectedCategory.icon)
                                            Text(selectedCategory.rawValue)
                                            Spacer()
                                            Image(systemName: "chevron.down")
                                        }
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 12)
                                        .background(Color.white.opacity(0.1))
                                        .cornerRadius(10)
                                    }
                                }
                                
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Priority")
                                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                                        .foregroundColor(.white)
                                    
                                    Menu {
                                        ForEach(TaskPriority.allCases, id: \.self) { priority in
                                            Button(action: {
                                                selectedPriority = priority
                                            }) {
                                                HStack {
                                                    Circle()
                                                        .fill(priorityColor(priority))
                                                        .frame(width: 12, height: 12)
                                                    Text(priority.rawValue)
                                                }
                                            }
                                        }
                                    } label: {
                                        HStack {
                                            Circle()
                                                .fill(priorityColor(selectedPriority))
                                                .frame(width: 12, height: 12)
                                            Text(selectedPriority.rawValue)
                                            Spacer()
                                            Image(systemName: "chevron.down")
                                        }
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 12)
                                        .background(Color.white.opacity(0.1))
                                        .cornerRadius(10)
                                    }
                                }
                            }
                            
                            // Due Date
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("Due Date")
                                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                                        .foregroundColor(.white)
                                    
                                    Spacer()
                                    
                                    Toggle("", isOn: $hasDueDate)
                                        .toggleStyle(SwitchToggleStyle(tint: Color("ButtonColor")))
                                }
                                
                                if hasDueDate {
                                    Button(action: {
                                        showingDatePicker = true
                                    }) {
                                        HStack {
                                            Image(systemName: "calendar")
                                            Text(formatDate(dueDate))
                                            Spacer()
                                            Image(systemName: "chevron.right")
                                        }
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 12)
                                        .background(Color.white.opacity(0.1))
                                        .cornerRadius(10)
                                    }
                                }
                            }
                            
                            // Difficulty Level
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("Difficulty Level")
                                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                                        .foregroundColor(.white)
                                    
                                    Spacer()
                                    
                                    Text("\(difficultyLevel)/5")
                                        .font(.system(size: 14, weight: .medium, design: .rounded))
                                        .foregroundColor(Color("ButtonColor"))
                                }
                                
                                HStack(spacing: 8) {
                                    ForEach(1...5, id: \.self) { level in
                                        Button(action: {
                                            difficultyLevel = level
                                        }) {
                                            Image(systemName: level <= difficultyLevel ? "star.fill" : "star")
                                                .font(.system(size: 20))
                                                .foregroundColor(level <= difficultyLevel ? Color("ButtonColor") : .white.opacity(0.3))
                                        }
                                    }
                                    
                                    Spacer()
                                }
                            }
                            
                            // Estimated Hours
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("Estimated Hours")
                                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                                        .foregroundColor(.white)
                                    
                                    Spacer()
                                    
                                    Text(String(format: "%.1f hrs", estimatedHours))
                                        .font(.system(size: 14, weight: .medium, design: .rounded))
                                        .foregroundColor(Color("ButtonColor"))
                                }
                                
                                Slider(value: $estimatedHours, in: 0.5...24.0, step: 0.5)
                                    .accentColor(Color("ButtonColor"))
                            }
                            
                            // Project Selection
                            if !dataService.projects.isEmpty {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Project (Optional)")
                                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                                        .foregroundColor(.white)
                                    
                                    Menu {
                                        Button("No Project") {
                                            selectedProjectId = nil
                                        }
                                        
                                        ForEach(dataService.projects) { project in
                                            Button(project.name) {
                                                selectedProjectId = project.id
                                            }
                                        }
                                    } label: {
                                        HStack {
                                            Text(selectedProject?.name ?? "Select Project")
                                            Spacer()
                                            Image(systemName: "chevron.down")
                                        }
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 12)
                                        .background(Color.white.opacity(0.1))
                                        .cornerRadius(10)
                                    }
                                }
                            }
                            
                            // Tags
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Tags (Optional)")
                                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                                    .foregroundColor(.white)
                                
                                TextField("Enter tags separated by commas", text: $tags)
                                    .textFieldStyle(CustomTextFieldStyle())
                            }
                        }
                        .padding(.horizontal, 24)
                        
                        // Create Button
                        Button(action: createTask) {
                            Text("Create Task")
                                .font(.system(size: 18, weight: .semibold, design: .rounded))
                                .foregroundColor(Color("BackgroundColor"))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(Color("ButtonColor"))
                                .cornerRadius(12)
                        }
                        .disabled(title.isEmpty)
                        .opacity(title.isEmpty ? 0.6 : 1.0)
                        .padding(.horizontal, 24)
                        .padding(.bottom, 32)
                    }
                }
            }
            .navigationTitle("New Task")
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
        .sheet(isPresented: $showingDatePicker) {
            DatePickerView(selectedDate: $dueDate, isPresented: $showingDatePicker)
        }
    }
    
    private var selectedProject: ProjectModel? {
        guard let projectId = selectedProjectId else { return nil }
        return dataService.projects.first { $0.id == projectId }
    }
    
    private func createTask() {
        let tagArray = tags.split(separator: ",").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        
        let newTask = TaskModel(
            title: title,
            description: description,
            priority: selectedPriority,
            category: selectedCategory,
            dueDate: hasDueDate ? dueDate : nil,
            projectId: selectedProjectId,
            estimatedHours: estimatedHours,
            tags: tagArray,
            difficultyLevel: difficultyLevel
        )
        
        taskViewModel.addTask(newTask)
        presentationMode.wrappedValue.dismiss()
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
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
}

struct DatePickerView: View {
    @Binding var selectedDate: Date
    @Binding var isPresented: Bool
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("BackgroundColor")
                    .ignoresSafeArea()
                
                VStack {
                    DatePicker(
                        "Due Date",
                        selection: $selectedDate,
                        in: Date()...,
                        displayedComponents: [.date, .hourAndMinute]
                    )
                    .datePickerStyle(WheelDatePickerStyle())
                    .preferredColorScheme(.dark)
                    
                    Spacer()
                }
                .padding()
            }
            .navigationTitle("Select Due Date")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(content: {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        isPresented = false
                    }
                    .foregroundColor(.white)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        isPresented = false
                    }
                    .foregroundColor(Color("ButtonColor"))
                }
            })
        }
    }
}

#Preview {
    AddTaskView()
}
