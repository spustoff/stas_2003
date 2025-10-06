//
//  OnboardingView.swift
//  TaskRoad Master
//
//  Created by Вячеслав on 10/6/25.
//

import SwiftUI

struct OnboardingView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @StateObject private var authService = AuthService.shared
    @State private var currentPage = 0
    
    private let pages = OnboardingPage.allPages
    
    var body: some View {
        ZStack {
            // Background
            Color("BackgroundColor")
                .ignoresSafeArea()
            
            if currentPage < pages.count {
                // Onboarding Pages
                TabView(selection: $currentPage) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        OnboardingPageView(page: pages[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .always))
                .indexViewStyle(PageIndexViewStyle(backgroundDisplayMode: .always))
                
                // Navigation Controls
                VStack {
                    Spacer()
                    
                    HStack {
                        // Skip Button
                        if currentPage < pages.count - 1 {
                            Button("Skip") {
                                withAnimation(.easeInOut(duration: 0.5)) {
                                    currentPage = pages.count - 1
                                }
                            }
                            .foregroundColor(.white.opacity(0.7))
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                        } else {
                            Spacer()
                        }
                        
                        Spacer()
                        
                        // Next/Get Started Button
                        Button(action: {
                            if currentPage < pages.count - 1 {
                                withAnimation(.easeInOut(duration: 0.5)) {
                                    currentPage += 1
                                }
                            } else {
                                // Сразу переходим в приложение без создания аккаунта
                                authService.continueAsGuest()
                                hasCompletedOnboarding = true
                            }
                        }) {
                            HStack {
                                Text(currentPage < pages.count - 1 ? "Next" : "Get Started")
                                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                                
                                Image(systemName: "arrow.right")
                                    .font(.system(size: 14, weight: .semibold))
                            }
                            .foregroundColor(Color("BackgroundColor"))
                            .padding(.horizontal, 24)
                            .padding(.vertical, 12)
                            .background(Color("ButtonColor"))
                            .clipShape(Capsule())
                        }
                    }
                    .padding(.horizontal, 32)
                    .padding(.bottom, 50)
                }
            }
        }
    }
}

struct OnboardingPageView: View {
    let page: OnboardingPage
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Animation/Icon
            ZStack {
                Circle()
                    .fill(Color("AccentGreen").opacity(0.2))
                    .frame(width: 200, height: 200)
                
                Image(systemName: page.icon)
                    .font(.system(size: 80, weight: .light))
                    .foregroundColor(Color("AccentGreen"))
            }
            .scaleEffect(1.0)
            .animation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true), value: UUID())
            
            VStack(spacing: 20) {
                // Title
                Text(page.title)
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                
                // Description
                Text(page.description)
                    .font(.system(size: 18, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .lineLimit(nil)
                    .padding(.horizontal, 32)
            }
            
            Spacer()
        }
        .padding()
    }
}


struct CustomTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.white.opacity(0.1))
            .cornerRadius(10)
            .foregroundColor(.white)
            .font(.system(size: 16, weight: .medium, design: .rounded))
    }
}

// MARK: - Onboarding Data

struct OnboardingPage {
    let title: String
    let description: String
    let icon: String
    
    static let allPages = [
        OnboardingPage(
            title: "Welcome to TaskRoad Master",
            description: "Transform your productivity with gamified task management. Turn everyday tasks into exciting challenges and achievements.",
            icon: "star.fill"
        ),
        OnboardingPage(
            title: "Gamified Experience",
            description: "Earn points, unlock achievements, and level up as you complete tasks. Make productivity fun and engaging.",
            icon: "gamecontroller.fill"
        ),
        OnboardingPage(
            title: "Team Collaboration",
            description: "Work together with your team in real-time. Share projects, assign tasks, and celebrate achievements together.",
            icon: "person.3.fill"
        ),
        OnboardingPage(
            title: "Visual Timeline",
            description: "Track your progress with beautiful, interactive timelines. See your journey and stay motivated to reach your goals.",
            icon: "chart.line.uptrend.xyaxis"
        ),
        OnboardingPage(
            title: "Ready to Start?",
            description: "Join thousands of users who have transformed their productivity. Your journey to becoming a TaskMaster begins now!",
            icon: "rocket.fill"
        )
    ]
}

#Preview {
    OnboardingView()
}
