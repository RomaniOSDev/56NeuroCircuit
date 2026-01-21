//
//  ProfileView.swift
//  56NeuroCircuit
//
//  Created by Роман Главацкий on 17.01.2026.
//

import SwiftUI
import Combine
import StoreKit
import UIKit

struct ProfileView: View {
    @StateObject private var profileManager = ProfileManager()
    @State private var showingSettings = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.ncNeuralDark.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Profile Header
                        VStack(spacing: 16) {
                            Image(systemName: "person.circle.fill")
                                .font(.system(size: 80))
                                .foregroundColor(.ncNeuralSpark)
                            
                            Text(profileManager.profile.name)
                                .font(.title2)
                                .foregroundColor(.white)
                                .fontWeight(.semibold)
                            
                            Text("Level: \(profileManager.profile.fitnessLevel.rawValue)")
                                .font(.subheadline)
                                .foregroundColor(.ncNeuralText)
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.ncNeuralPath.opacity(0.3))
                        .cornerRadius(16)
                        
                        // Overall Statistics
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Overall Statistics")
                                .font(.headline)
                                .foregroundColor(.ncNeuralSpark)
                            
                            let progress = profileManager.loadProgress()
                            
                            StatRow(icon: "flame.fill", title: "Best NSI", value: String(format: "%.2f", progress.bestNSI), color: .ncNeuralSpark)
                            StatRow(icon: "figure.run", title: "Total Sessions", value: "\(progress.totalSessions)", color: .ncNeuralText)
                            StatRow(icon: "clock.fill", title: "Total Time", value: String(format: "%.0f hours", progress.totalMinutes / 60), color: .ncNeuralText)
                            StatRow(icon: "repeat", title: "Total Rounds", value: "\(progress.totalRounds)", color: .ncNeuralText)
                            StatRow(icon: "bolt.fill", title: "Avg Reaction", value: String(format: "%.2fs", progress.averageReactionTime), color: .ncNeuralText)
                        }
                        .padding()
                        .background(Color.ncNeuralPath.opacity(0.3))
                        .cornerRadius(16)
                        
                        // Achievements
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Achievements")
                                .font(.headline)
                                .foregroundColor(.ncNeuralSpark)
                            
                            let achievements = profileManager.loadAchievements()
                            let unlockedCount = achievements.filter { $0.isUnlocked }.count
                            
                            Text("\(unlockedCount) / \(achievements.count) Unlocked")
                                .font(.subheadline)
                                .foregroundColor(.ncNeuralText)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    ForEach(achievements) { achievement in
                                        AchievementBadge(achievement: achievement)
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                        .padding()
                        .background(Color.ncNeuralPath.opacity(0.3))
                        .cornerRadius(16)
                        
                        // Settings Button
                        Button(action: {
                            showingSettings = true
                        }) {
                            HStack {
                                Image(systemName: "gearshape.fill")
                                Text("Settings")
                                Spacer()
                                Image(systemName: "chevron.right")
                            }
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.ncNeuralPath.opacity(0.3))
                            .cornerRadius(12)
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showingSettings) {
                SettingsView(profileManager: profileManager)
            }
        }
    }
}

struct StatRow: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(color)
                .frame(width: 24)
            
            Text(title)
                .foregroundColor(.ncNeuralText)
            
            Spacer()
            
            Text(value)
                .foregroundColor(.white)
                .fontWeight(.semibold)
        }
    }
}

struct AchievementBadge: View {
    let achievement: Achievement
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: achievement.icon)
                .font(.title2)
                .foregroundColor(achievement.isUnlocked ? .ncNeuralSpark : .ncNeuralPath)
            
            Text(achievement.title)
                .font(.caption2)
                .foregroundColor(achievement.isUnlocked ? .white : .ncNeuralPath)
                .multilineTextAlignment(.center)
                .frame(width: 80)
        }
        .padding()
        .frame(width: 100, height: 100)
        .background(achievement.isUnlocked ? Color.ncNeuralSpark.opacity(0.2) : Color.ncNeuralPath.opacity(0.2))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(achievement.isUnlocked ? Color.ncNeuralSpark : Color.ncNeuralPath, lineWidth: 2)
        )
    }
}

// MARK: - Settings View
struct SettingsView: View {
    @ObservedObject var profileManager: ProfileManager
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.ncNeuralDark.ignoresSafeArea()
                
                Form {
                    Section(header: Text("Profile").foregroundColor(.ncNeuralSpark)) {
                        TextField("Name", text: $profileManager.profile.name)
                            .foregroundColor(.white)
                        
                        Picker("Fitness Level", selection: $profileManager.profile.fitnessLevel) {
                            ForEach(FitnessLevel.allCases, id: \.self) { level in
                                Text(level.rawValue).tag(level)
                            }
                        }
                        .foregroundColor(.white)
                        
                        Stepper("Age: \(profileManager.profile.age)", value: $profileManager.profile.age, in: 10...100)
                            .foregroundColor(.white)
                    }
                    .listRowBackground(Color.ncNeuralPath.opacity(0.3))
                    
                    Section(header: Text("Preferences").foregroundColor(.ncNeuralSpark)) {
                        Toggle("Sound Effects", isOn: $profileManager.profile.soundEnabled)
                            .foregroundColor(.white)
                        
                        Toggle("Notifications", isOn: $profileManager.profile.notificationsEnabled)
                            .foregroundColor(.white)
                    }
                    .listRowBackground(Color.ncNeuralPath.opacity(0.3))
                    
                    Section(header: Text("Goals").foregroundColor(.ncNeuralSpark)) {
                        Stepper("Target NSI: \(String(format: "%.1f", profileManager.profile.targetNSI))", 
                               value: $profileManager.profile.targetNSI, in: 0.0...10.0, step: 0.1)
                            .foregroundColor(.white)
                        
                        Stepper("Sessions per Week: \(profileManager.profile.targetSessionsPerWeek)", 
                               value: $profileManager.profile.targetSessionsPerWeek, in: 1...14)
                            .foregroundColor(.white)
                    }
                    .listRowBackground(Color.ncNeuralPath.opacity(0.3))
                    
                    Section(header: Text("About").foregroundColor(.ncNeuralSpark)) {
                        SettingsRow(
                            icon: "star.fill",
                            title: "Rate Us",
                            color: .ncNeuralSpark
                        ) {
                            rateApp()
                        }
                        
                        SettingsRow(
                            icon: "lock.shield.fill",
                            title: "Privacy Policy",
                            color: .ncNeuralText
                        ) {
                            openURL("https://www.termsfeed.com/live/5aac63cb-f41b-41e6-9184-330b8e7f1e81")
                        }
                        
                        SettingsRow(
                            icon: "doc.text.fill",
                            title: "Terms of Service",
                            color: .ncNeuralText
                        ) {
                            openURL("https://www.termsfeed.com/live/9fa05b61-511c-4f15-bbcd-82e1bef3ff96")
                        }
                    }
                    .listRowBackground(Color.ncNeuralPath.opacity(0.3))
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        profileManager.saveProfile()
                        dismiss()
                    }
                    .foregroundColor(.ncNeuralSpark)
                }
            }
        }
    }
    
    private func rateApp() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }
    
    private func openURL(_ urlString: String) {
        if let url = URL(string: urlString) {
            UIApplication.shared.open(url)
        }
    }
}

struct SettingsRow: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                    .frame(width: 24)
                
                Text(title)
                    .foregroundColor(.white)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.ncNeuralPath)
                    .font(.caption)
            }
        }
    }
}

// MARK: - Profile Manager
class ProfileManager: ObservableObject {
    @Published var profile = UserProfile()
    private let storage = ProgressStorage()
    
    init() {
        loadProfile()
    }
    
    func loadProfile() -> UserProfile {
        if let data = UserDefaults.standard.data(forKey: "user_profile"),
           let loaded = try? JSONDecoder().decode(UserProfile.self, from: data) {
            profile = loaded
            return loaded
        }
        return UserProfile()
    }
    
    func saveProfile() {
        if let encoded = try? JSONEncoder().encode(profile) {
            UserDefaults.standard.set(encoded, forKey: "user_profile")
        }
    }
    
    func loadProgress() -> UserProgress {
        return storage.loadProgress()
    }
    
    func loadAchievements() -> [Achievement] {
        return storage.loadAchievements()
    }
}

// MARK: - User Profile Model
struct UserProfile: Codable {
    var name: String = "User"
    var age: Int = 30
    var fitnessLevel: FitnessLevel = .intermediate
    var soundEnabled: Bool = true
    var notificationsEnabled: Bool = true
    var targetNSI: Double = 2.5
    var targetSessionsPerWeek: Int = 3
}

enum FitnessLevel: String, CaseIterable, Codable {
    case beginner = "Beginner"
    case intermediate = "Intermediate"
    case advanced = "Advanced"
    case expert = "Expert"
}
