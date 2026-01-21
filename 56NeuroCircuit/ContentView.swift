//
//  ContentView.swift
//  56NeuroCircuit
//
//  Created by Роман Главацкий on 17.01.2026.
//

import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0
    @State private var showOnboarding = false
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // Home Screen
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)
            
            // Main Screen - Circuit Builder
            NavigationView {
                CircuitBuilderView()
            }
            .tabItem {
                Label("Circuit", systemImage: "figure.run")
            }
            .tag(1)
            
            // Training Programs
            TrainingProgramsView()
                .tabItem {
                    Label("Programs", systemImage: "list.bullet.rectangle")
                }
                .tag(2)
            
            // Cognitive Games Library
            CognitiveGamesLibrary()
                .tabItem {
                    Label("Games", systemImage: "brain.head.profile")
                }
                .tag(3)
            
            // Profile
            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person.circle")
                }
                .tag(4)
        }
        .tint(.ncNeuralSpark)
        .accentColor(.ncNeuralSpark)
        .onAppear {
            // Check if onboarding should be shown
            showOnboarding = !OnboardingManager.hasCompletedOnboarding
            
            // Configure tab bar appearance
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = UIColor(Color.ncNeuralDark)
            appearance.shadowColor = UIColor(Color.ncNeuralPath)
            
            // Selected tab item
            appearance.stackedLayoutAppearance.selected.iconColor = UIColor(Color.ncNeuralSpark)
            appearance.stackedLayoutAppearance.selected.titleTextAttributes = [
                .foregroundColor: UIColor(Color.ncNeuralSpark)
            ]
            
            // Normal tab item
            appearance.stackedLayoutAppearance.normal.iconColor = UIColor(Color.ncNeuralPath)
            appearance.stackedLayoutAppearance.normal.titleTextAttributes = [
                .foregroundColor: UIColor(Color.ncNeuralPath)
            ]
            
            UITabBar.appearance().standardAppearance = appearance
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
        .preferredColorScheme(.dark) // Force dark mode always
        .fullScreenCover(isPresented: $showOnboarding) {
            OnboardingView(isPresented: $showOnboarding)
        }
    }
}

#Preview {
    ContentView()
}