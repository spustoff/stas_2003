//
//  ProjectTimelineView.swift
//  TaskRoad Master
//
//  Created by Вячеслав on 10/6/25.
//

import SwiftUI

struct ProjectTimelineView: View {
    @StateObject private var dataService = DataService.shared
    @State private var showingAddProject = false
    @State private var selectedProject: ProjectModel?
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("BackgroundColor")
                    .ignoresSafeArea()
                
                if dataService.projects.isEmpty {
                    EmptyProjectsView {
                        showingAddProject = true
                    }
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(dataService.projects) { project in
                                ProjectTimelineCard(project: project) {
                                    selectedProject = project
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 16)
                        .padding(.bottom, 100)
                    }
                }
                
                // Floating Add Button
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        
                        Button(action: {
                            showingAddProject = true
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
            .navigationTitle("Projects")
            .navigationBarTitleDisplayMode(.large)
            .preferredColorScheme(.dark)
        }
        .sheet(isPresented: $showingAddProject) {
            AddProjectView()
        }
        .sheet(item: $selectedProject) { project in
            ProjectDetailView(project: project)
        }
    }
}

struct ProjectTimelineCard: View {
    let project: ProjectModel
    let onTap: () -> Void
    @StateObject private var dataService = DataService.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(project.name)
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text(project.description)
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.8))
                        .lineLimit(2)
                }
                
                Spacer()
                
                // Status Badge
                StatusBadge(status: project.status)
            }
            
            // Progress Section
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Progress")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundColor(.white.opacity(0.8))
                    
                    Spacer()
                    
                    Text("\(project.completedTasks)/\(project.totalTasks) tasks")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.7))
                }
                
                ProgressView(value: project.progress)
                    .progressViewStyle(LinearProgressViewStyle(tint: Color(project.color)))
                    .scaleEffect(x: 1, y: 2, anchor: .center)
                
                Text("\(Int(project.progress * 100))% Complete")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(Color(project.color))
            }
            
            // Timeline Section
            if !project.milestones.isEmpty {
                TimelineView(milestones: project.milestones)
            }
            
            // Footer
            HStack {
                // Start Date
                HStack(spacing: 4) {
                    Image(systemName: "calendar")
                        .font(.system(size: 12))
                    Text(formatDate(project.startDate))
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                }
                .foregroundColor(.white.opacity(0.7))
                
                Spacer()
                
                // Days Remaining
                if let endDate = project.endDate {
                    HStack(spacing: 4) {
                        Image(systemName: "clock")
                            .font(.system(size: 12))
                        
                        let daysRemaining = project.daysRemaining
                        Text(daysRemaining > 0 ? "\(daysRemaining) days left" : "Overdue")
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                    }
                    .foregroundColor(project.isOverdue ? .red : .white.opacity(0.7))
                }
                
                // Team Members Count
                if !project.teamMembers.isEmpty {
                    HStack(spacing: 4) {
                        Image(systemName: "person.2")
                            .font(.system(size: 12))
                        Text("\(project.teamMembers.count)")
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                    }
                    .foregroundColor(.white.opacity(0.7))
                }
            }
        }
        .padding(20)
        .background(Color.white.opacity(0.08))
        .cornerRadius(16)
        .onTapGesture {
            onTap()
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        return formatter.string(from: date)
    }
}

struct StatusBadge: View {
    let status: ProjectStatus
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: status.icon)
                .font(.system(size: 10))
            
            Text(status.rawValue)
                .font(.system(size: 12, weight: .semibold, design: .rounded))
        }
        .foregroundColor(.white)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(statusColor.opacity(0.8))
        .cornerRadius(8)
    }
    
    private var statusColor: Color {
        switch status {
        case .planning: return .blue
        case .active: return Color("AccentGreen")
        case .onHold: return .orange
        case .completed: return .purple
        case .cancelled: return .red
        }
    }
}

struct TimelineView: View {
    let milestones: [Milestone]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Milestones")
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundColor(.white.opacity(0.8))
            
            VStack(spacing: 8) {
                ForEach(milestones.prefix(3)) { milestone in
                    TimelineMilestone(milestone: milestone)
                }
                
                if milestones.count > 3 {
                    Text("+ \(milestones.count - 3) more milestones")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.6))
                        .padding(.leading, 24)
                }
            }
        }
    }
}

struct TimelineMilestone: View {
    let milestone: Milestone
    
    var body: some View {
        HStack(spacing: 12) {
            // Timeline Dot
            Circle()
                .fill(milestone.isCompleted ? Color("AccentGreen") : Color.white.opacity(0.3))
                .frame(width: 12, height: 12)
                .overlay(
                    Circle()
                        .stroke(Color.white.opacity(0.2), lineWidth: 2)
                )
            
            VStack(alignment: .leading, spacing: 2) {
                Text(milestone.title)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(.white)
                    .strikethrough(milestone.isCompleted)
                
                Text(formatDate(milestone.dueDate))
                    .font(.system(size: 12, weight: .regular, design: .rounded))
                    .foregroundColor(.white.opacity(0.6))
            }
            
            Spacer()
            
            if milestone.isCompleted {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 16))
                    .foregroundColor(Color("AccentGreen"))
            }
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        return formatter.string(from: date)
    }
}

struct EmptyProjectsView: View {
    let onAddProject: () -> Void
    
    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "folder.badge.plus")
                .font(.system(size: 60))
                .foregroundColor(.white.opacity(0.5))
            
            VStack(spacing: 8) {
                Text("No Projects Yet")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Text("Create your first project to organize your tasks and track progress over time.")
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            
            Button(action: onAddProject) {
                HStack {
                    Image(systemName: "plus")
                    Text("Create Project")
                }
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundColor(Color("BackgroundColor"))
                .padding(.horizontal, 32)
                .padding(.vertical, 16)
                .background(Color("ButtonColor"))
                .cornerRadius(12)
            }
        }
    }
}

struct AddProjectView: View {
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var dataService = DataService.shared
    @StateObject private var authService = AuthService.shared
    
    @State private var name = ""
    @State private var description = ""
    @State private var startDate = Date()
    @State private var endDate = Calendar.current.date(byAdding: .month, value: 1, to: Date()) ?? Date()
    @State private var hasEndDate = true
    @State private var selectedColor = "#3cc45b"
    @State private var priority = TaskPriority.medium
    
    private let projectColors = ["#3cc45b", "#fcc418", "#ff6b6b", "#4ecdc4", "#45b7d1", "#96ceb4", "#feca57", "#ff9ff3"]
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("BackgroundColor")
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header
                        VStack(spacing: 16) {
                            Image(systemName: "folder.badge.plus")
                                .font(.system(size: 50))
                                .foregroundColor(Color("ButtonColor"))
                            
                            Text("Create New Project")
                                .font(.system(size: 24, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                        }
                        .padding(.top, 20)
                        
                        // Form
                        VStack(spacing: 20) {
                            // Name
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Project Name")
                                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                                    .foregroundColor(.white)
                                
                                TextField("Enter project name", text: $name)
                                    .textFieldStyle(CustomTextFieldStyle())
                            }
                            
                            // Description
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Description")
                                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                                    .foregroundColor(.white)
                                
                                TextField("Enter project description", text: $description)
                                    .textFieldStyle(CustomTextFieldStyle())
                            }
                            
                            // Dates
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Timeline")
                                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                                    .foregroundColor(.white)
                                
                                DatePicker("Start Date", selection: $startDate, displayedComponents: .date)
                                    .datePickerStyle(CompactDatePickerStyle())
                                    .preferredColorScheme(.dark)
                                
                                HStack {
                                    Text("End Date")
                                        .font(.system(size: 16, weight: .medium, design: .rounded))
                                        .foregroundColor(.white)
                                    
                                    Spacer()
                                    
                                    Toggle("", isOn: $hasEndDate)
                                        .toggleStyle(SwitchToggleStyle(tint: Color("ButtonColor")))
                                }
                                
                                if hasEndDate {
                                    DatePicker("End Date", selection: $endDate, in: startDate..., displayedComponents: .date)
                                        .datePickerStyle(CompactDatePickerStyle())
                                        .preferredColorScheme(.dark)
                                }
                            }
                            
                            // Priority
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Priority")
                                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                                    .foregroundColor(.white)
                                
                                HStack(spacing: 12) {
                                    ForEach(TaskPriority.allCases, id: \.self) { priorityOption in
                                        Button(action: {
                                            priority = priorityOption
                                        }) {
                                            HStack(spacing: 6) {
                                                Circle()
                                                    .fill(priorityColor(priorityOption))
                                                    .frame(width: 12, height: 12)
                                                
                                                Text(priorityOption.rawValue)
                                                    .font(.system(size: 14, weight: .medium, design: .rounded))
                                            }
                                            .foregroundColor(priority == priorityOption ? Color("BackgroundColor") : .white)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 8)
                                            .background(priority == priorityOption ? Color("ButtonColor") : Color.white.opacity(0.1))
                                            .cornerRadius(8)
                                        }
                                    }
                                }
                            }
                            
                            // Color Selection
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Project Color")
                                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                                    .foregroundColor(.white)
                                
                                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 12) {
                                    ForEach(projectColors, id: \.self) { color in
                                        Button(action: {
                                            selectedColor = color
                                        }) {
                                            Circle()
                                                .fill(Color(color))
                                                .frame(width: 40, height: 40)
                                                .overlay(
                                                    Circle()
                                                        .stroke(Color.white, lineWidth: selectedColor == color ? 3 : 0)
                                                )
                                        }
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 24)
                        
                        // Create Button
                        Button(action: createProject) {
                            Text("Create Project")
                                .font(.system(size: 18, weight: .semibold, design: .rounded))
                                .foregroundColor(Color("BackgroundColor"))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(Color("ButtonColor"))
                                .cornerRadius(12)
                        }
                        .disabled(name.isEmpty)
                        .opacity(name.isEmpty ? 0.6 : 1.0)
                        .padding(.horizontal, 24)
                        .padding(.bottom, 32)
                    }
                }
            }
            .navigationTitle("New Project")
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
    
    private func createProject() {
        let newProject = ProjectModel(
            name: name,
            description: description,
            startDate: startDate,
            endDate: hasEndDate ? endDate : nil,
            color: selectedColor,
            ownerId: authService.currentUser?.id,
            priority: priority
        )
        
        dataService.addProject(newProject)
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
}

struct ProjectDetailView: View {
    @Environment(\.presentationMode) var presentationMode
    let project: ProjectModel
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("BackgroundColor")
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Project Header
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text(project.name)
                                        .font(.system(size: 24, weight: .bold, design: .rounded))
                                        .foregroundColor(.white)
                                    
                                    Text(project.description)
                                        .font(.system(size: 16, weight: .medium, design: .rounded))
                                        .foregroundColor(.white.opacity(0.8))
                                }
                                
                                Spacer()
                                
                                StatusBadge(status: project.status)
                            }
                            
                            // Progress
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("Overall Progress")
                                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                                        .foregroundColor(.white)
                                    
                                    Spacer()
                                    
                                    Text("\(Int(project.progress * 100))%")
                                        .font(.system(size: 16, weight: .bold, design: .rounded))
                                        .foregroundColor(Color(project.color))
                                }
                                
                                ProgressView(value: project.progress)
                                    .progressViewStyle(LinearProgressViewStyle(tint: Color(project.color)))
                                    .scaleEffect(x: 1, y: 2, anchor: .center)
                            }
                        }
                        .padding(20)
                        .background(Color.white.opacity(0.08))
                        .cornerRadius(16)
                        
                        // Project Details would go here
                        Text("Project details and task management coming soon!")
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.7))
                            .multilineTextAlignment(.center)
                            .padding(40)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 20)
                }
            }
            .navigationTitle("Project Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") {
                        presentationMode.wrappedValue.dismiss()
                    }
                    .foregroundColor(.white)
                }
            }
            .preferredColorScheme(.dark)
        }
    }
}

#Preview {
    ProjectTimelineView()
}
