//
//  OnboardingView.swift
//  56NeuroCircuit
//
//  Created by Роман Главацкий on 17.01.2026.
//

import SwiftUI

struct OnboardingView: View {
    @Binding var isPresented: Bool
    @State private var currentPage = 0
    
    private let pages: [OnboardingPage] = [
        OnboardingPage(
            title: "Train Your Body",
            description: "Combine physical exercises with cognitive challenges to build endurance and mental resilience.",
            icon: "figure.run",
            color: .ncNeuralSpark
        ),
        OnboardingPage(
            title: "Charge Your Mind",
            description: "Solve math problems, remember patterns, and react quickly while your body is under stress.",
            icon: "brain.head.profile",
            color: .ncNeuralSpark
        ),
        OnboardingPage(
            title: "Track Your Progress",
            description: "Monitor your Neuro-Stamina Index (NSI) and unlock achievements as you improve.",
            icon: "chart.line.uptrend.xyaxis",
            color: .ncNeuralSpark
        )
    ]
    
    var body: some View {
        ZStack {
            Color.ncNeuralDark.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Page Content
                TabView(selection: $currentPage) {
                    ForEach(Array(pages.enumerated()), id: \.offset) { index, page in
                        OnboardingPageView(page: page)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                
                // Bottom Controls
                VStack(spacing: 16) {
                    // Page Indicators
                    HStack(spacing: 8) {
                        ForEach(0..<pages.count, id: \.self) { index in
                            Circle()
                                .fill(index == currentPage ? Color.ncNeuralSpark : Color.ncNeuralPath.opacity(0.3))
                                .frame(width: 8, height: 8)
                                .animation(.easeInOut, value: currentPage)
                        }
                    }
                    .padding(.bottom, 8)
                    
                    // Action Button
                    Button(action: {
                        if currentPage < pages.count - 1 {
                            withAnimation {
                                currentPage += 1
                            }
                        } else {
                            completeOnboarding()
                        }
                    }) {
                        Text(currentPage < pages.count - 1 ? "Next" : "Get Started")
                            .font(.headline)
                            .foregroundColor(.ncNeuralDark)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.ncNeuralSpark)
                            .cornerRadius(12)
                    }
                    .padding(.horizontal, 40)
                    .padding(.bottom, 40)
                }
            }
        }
    }
    
    private func completeOnboarding() {
        UserDefaults.standard.set(true, forKey: "has_completed_onboarding")
        isPresented = false
    }
}

struct OnboardingPage {
    let title: String
    let description: String
    let icon: String
    let color: Color
}

struct OnboardingPageView: View {
    let page: OnboardingPage
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Icon
            Image(systemName: page.icon)
                .font(.system(size: 100))
                .foregroundColor(page.color)
                .padding(.bottom, 20)
            
            // Title
            Text(page.title)
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
            
            // Description
            Text(page.description)
                .font(.title3)
                .foregroundColor(.ncNeuralText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Spacer()
        }
    }
}

// MARK: - Onboarding Manager
class OnboardingManager {
    static var hasCompletedOnboarding: Bool {
        UserDefaults.standard.bool(forKey: "has_completed_onboarding")
    }
    
    static func resetOnboarding() {
        UserDefaults.standard.removeObject(forKey: "has_completed_onboarding")
    }
}
