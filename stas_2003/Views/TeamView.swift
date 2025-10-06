//
//  TeamView.swift
//  TaskRoad Master
//
//  Created by Вячеслав on 10/6/25.
//

import SwiftUI

struct TeamView: View {
    @StateObject private var dataService = DataService.shared
    @State private var showingCreateTeam = false
    @State private var showingJoinTeam = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("BackgroundColor")
                    .ignoresSafeArea()
                
                if dataService.teams.isEmpty {
                    EmptyTeamView(
                        onCreateTeam: { showingCreateTeam = true },
                        onJoinTeam: { showingJoinTeam = true }
                    )
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(dataService.teams) { team in
                                TeamCard(team: team)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 16)
                    }
                }
            }
            .navigationTitle("Teams")
            .navigationBarTitleDisplayMode(.large)
            .toolbar(content: {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button(action: { showingCreateTeam = true }) {
                            Label("Create Team", systemImage: "plus.circle")
                        }
                        
                        Button(action: { showingJoinTeam = true }) {
                            Label("Join Team", systemImage: "person.badge.plus")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .foregroundColor(.white)
                    }
                }
            })
            .preferredColorScheme(.dark)
        }
        .sheet(isPresented: $showingCreateTeam) {
            CreateTeamView()
        }
        .sheet(isPresented: $showingJoinTeam) {
            JoinTeamView()
        }
    }
}

struct EmptyTeamView: View {
    let onCreateTeam: () -> Void
    let onJoinTeam: () -> Void
    
    var body: some View {
        VStack(spacing: 32) {
            VStack(spacing: 20) {
                Image(systemName: "person.3.sequence")
                    .font(.system(size: 60))
                    .foregroundColor(.white.opacity(0.5))
                
                VStack(spacing: 8) {
                    Text("No Teams Yet")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text("Create or join a team to collaborate on projects and share achievements.")
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.7))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }
            }
            
            VStack(spacing: 16) {
                Button(action: onCreateTeam) {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                        Text("Create Team")
                    }
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundColor(Color("BackgroundColor"))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color("ButtonColor"))
                    .cornerRadius(12)
                }
                
                Button(action: onJoinTeam) {
                    HStack {
                        Image(systemName: "person.badge.plus")
                        Text("Join Team")
                    }
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(12)
                }
            }
            .padding(.horizontal, 32)
        }
    }
}

struct TeamCard: View {
    let team: TeamModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(team.name)
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text(team.description)
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.8))
                        .lineLimit(2)
                }
                
                Spacer()
                
                // Member Count
                VStack(spacing: 4) {
                    Text("\(team.memberCount)")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(Color("ButtonColor"))
                    
                    Text("members")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.7))
                }
            }
            
            // Team Stats
            HStack(spacing: 20) {
                StatItem(
                    title: "Projects",
                    value: "\(team.projectIds.count)",
                    icon: "folder.fill"
                )
                
                StatItem(
                    title: "Tasks Done",
                    value: "\(team.stats.totalTasksCompleted)",
                    icon: "checkmark.circle.fill"
                )
                
                StatItem(
                    title: "Score",
                    value: "\(Int(team.stats.teamProductivityScore))",
                    icon: "star.fill"
                )
            }
            
            // Recent Members
            if !team.members.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Recent Members")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundColor(.white.opacity(0.8))
                    
                    HStack(spacing: 8) {
                        ForEach(team.members.prefix(5)) { member in
                            MemberAvatar(member: member)
                        }
                        
                        if team.members.count > 5 {
                            Text("+\(team.members.count - 5)")
                                .font(.system(size: 12, weight: .semibold, design: .rounded))
                                .foregroundColor(.white.opacity(0.7))
                                .frame(width: 32, height: 32)
                                .background(Color.white.opacity(0.2))
                                .clipShape(Circle())
                        }
                    }
                }
            }
            
            // Invite Code (if available)
            if !team.inviteCode.isEmpty {
                HStack {
                    Text("Invite Code:")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.7))
                    
                    Text(team.inviteCode)
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(Color("ButtonColor"))
                    
                    Spacer()
                    
                    Button(action: {
                        UIPasteboard.general.string = team.inviteCode
                    }) {
                        Image(systemName: "doc.on.doc")
                            .font(.system(size: 12))
                            .foregroundColor(Color("ButtonColor"))
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.white.opacity(0.05))
                .cornerRadius(8)
            }
        }
        .padding(20)
        .background(Color.white.opacity(0.08))
        .cornerRadius(16)
    }
}

struct StatItem: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(Color("AccentGreen"))
            
            Text(value)
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            
            Text(title)
                .font(.system(size: 10, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.7))
        }
    }
}

struct MemberAvatar: View {
    let member: TeamMember
    
    var body: some View {
        ZStack {
            Circle()
                .fill(Color("AccentGreen"))
                .frame(width: 32, height: 32)
            
            if let avatar = member.avatar {
                Image(systemName: avatar)
                    .font(.system(size: 16))
                    .foregroundColor(.white)
            } else {
                Text(String(member.name.prefix(1)).uppercased())
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }
        }
        .overlay(
            Circle()
                .stroke(member.status == .active ? Color("AccentGreen") : Color.gray, lineWidth: 2)
        )
    }
}

struct CreateTeamView: View {
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var dataService = DataService.shared
    @StateObject private var authService = AuthService.shared
    
    @State private var teamName = ""
    @State private var teamDescription = ""
    @State private var isPublic = false
    @State private var maxMembers = 10
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("BackgroundColor")
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header
                        VStack(spacing: 16) {
                            Image(systemName: "person.3.sequence.fill")
                                .font(.system(size: 50))
                                .foregroundColor(Color("ButtonColor"))
                            
                            Text("Create New Team")
                                .font(.system(size: 24, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                        }
                        .padding(.top, 20)
                        
                        // Form
                        VStack(spacing: 20) {
                            // Team Name
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Team Name")
                                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                                    .foregroundColor(.white)
                                
                                TextField("Enter team name", text: $teamName)
                                    .textFieldStyle(CustomTextFieldStyle())
                            }
                            
                            // Description
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Description")
                                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                                    .foregroundColor(.white)
                                
                                TextField("Enter team description", text: $teamDescription)
                                    .textFieldStyle(CustomTextFieldStyle())
                            }
                            
                            // Settings
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Team Settings")
                                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                                    .foregroundColor(.white)
                                
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Public Team")
                                            .font(.system(size: 14, weight: .medium, design: .rounded))
                                            .foregroundColor(.white)
                                        
                                        Text("Anyone can find and join this team")
                                            .font(.system(size: 12, weight: .regular, design: .rounded))
                                            .foregroundColor(.white.opacity(0.7))
                                    }
                                    
                                    Spacer()
                                    
                                    Toggle("", isOn: $isPublic)
                                        .toggleStyle(SwitchToggleStyle(tint: Color("ButtonColor")))
                                }
                                
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Maximum Members")
                                        .font(.system(size: 14, weight: .medium, design: .rounded))
                                        .foregroundColor(.white)
                                    
                                    HStack {
                                        Text("\(maxMembers) members")
                                            .font(.system(size: 14, weight: .medium, design: .rounded))
                                            .foregroundColor(Color("ButtonColor"))
                                        
                                        Spacer()
                                        
                                        Stepper("", value: $maxMembers, in: 2...100, step: 5)
                                            .labelsHidden()
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 24)
                        
                        // Create Button
                        Button(action: createTeam) {
                            Text("Create Team")
                                .font(.system(size: 18, weight: .semibold, design: .rounded))
                                .foregroundColor(Color("BackgroundColor"))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(Color("ButtonColor"))
                                .cornerRadius(12)
                        }
                        .disabled(teamName.isEmpty)
                        .opacity(teamName.isEmpty ? 0.6 : 1.0)
                        .padding(.horizontal, 24)
                        .padding(.bottom, 32)
                    }
                }
            }
            .navigationTitle("New Team")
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
    
    private func createTeam() {
        guard let currentUser = authService.currentUser else { return }
        
        var newTeam = TeamModel(
            name: teamName,
            description: teamDescription,
            ownerId: currentUser.id,
            isPublic: isPublic,
            maxMembers: maxMembers
        )
        
        // Add creator as owner
        newTeam.addMember(currentUser, role: .owner)
        newTeam.generateNewInviteCode()
        
        dataService.addTeam(newTeam)
        presentationMode.wrappedValue.dismiss()
    }
}

struct JoinTeamView: View {
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var dataService = DataService.shared
    @StateObject private var authService = AuthService.shared
    
    @State private var inviteCode = ""
    @State private var showingAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("BackgroundColor")
                    .ignoresSafeArea()
                
                VStack(spacing: 32) {
                    // Header
                    VStack(spacing: 16) {
                        Image(systemName: "person.badge.plus")
                            .font(.system(size: 50))
                            .foregroundColor(Color("ButtonColor"))
                        
                        Text("Join Team")
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        
                        Text("Enter the invite code shared by your team leader")
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.8))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                    }
                    
                    // Invite Code Input
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Invite Code")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundColor(.white)
                        
                        TextField("Enter 6-digit code", text: $inviteCode)
                            .textFieldStyle(CustomTextFieldStyle())
                            .keyboardType(.numberPad)
                            .textContentType(.oneTimeCode)
                    }
                    .padding(.horizontal, 32)
                    
                    // Join Button
                    Button(action: joinTeam) {
                        Text("Join Team")
                            .font(.system(size: 18, weight: .semibold, design: .rounded))
                            .foregroundColor(Color("BackgroundColor"))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Color("ButtonColor"))
                            .cornerRadius(12)
                    }
                    .disabled(inviteCode.count != 6)
                    .opacity(inviteCode.count != 6 ? 0.6 : 1.0)
                    .padding(.horizontal, 32)
                    
                    Spacer()
                }
                .padding(.top, 40)
            }
            .navigationTitle("Join Team")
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
        .alert("Join Team", isPresented: $showingAlert) {
            Button("OK") { }
        } message: {
            Text(alertMessage)
        }
    }
    
    private func joinTeam() {
        guard let currentUser = authService.currentUser else { return }
        
        // In a real app, this would make an API call to find the team by invite code
        // For demo purposes, we'll simulate finding a team
        if let team = dataService.teams.first(where: { $0.inviteCode == inviteCode }) {
            var updatedTeam = team
            updatedTeam.addMember(currentUser, role: .member)
            dataService.updateTeam(updatedTeam)
            
            alertMessage = "Successfully joined \(team.name)!"
            showingAlert = true
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                presentationMode.wrappedValue.dismiss()
            }
        } else {
            alertMessage = "Invalid invite code. Please check and try again."
            showingAlert = true
        }
    }
}

#Preview {
    TeamView()
}
