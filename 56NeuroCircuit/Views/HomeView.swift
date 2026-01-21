//
//  HomeView.swift
//  56NeuroCircuit
//
//  Created by Роман Главацкий on 17.01.2026.
//

import SwiftUI

struct HomeView: View {
    @StateObject private var profileManager = ProfileManager()
    @StateObject private var storage = ProgressStorage()
    @State private var showingCircuitBuilder = false
    @State private var showingPrograms = false
    @State private var showingGames = false
    @State private var showingHistory = false
    
    private var progress: UserProgress {
        storage.loadProgress()
    }
    
    private var recentSession: CircuitSession? {
        progress.sessions.last
    }
    
    var body: some View {
        ZStack {
            Color.ncNeuralDark.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 12) {
                        Text("Neuro Circuit")
                            .font(.system(size: 42, weight: .bold, design: .rounded))
                            .foregroundColor(.ncNeuralSpark)
                        
                        Text("Train your body, charge your mind")
                            .font(.subheadline)
                            .foregroundColor(.ncNeuralText)
                    }
                    .padding(.top, 20)
                    
                    // Quick Stats
                    if progress.totalSessions > 0 {
                        QuickStatsView(progress: progress, recentSession: recentSession)
                    }
                    
                    // Main Actions Grid
                    LazyVGrid(columns: [
                        GridItem(.flexible(), spacing: 16),
                        GridItem(.flexible(), spacing: 16)
                    ], spacing: 16) {
                        ActionCard(
                            title: "Build Circuit",
                            subtitle: "Create custom workout",
                            icon: "figure.run",
                            color: .ncNeuralSpark
                        ) {
                            showingCircuitBuilder = true
                        }
                        
                        ActionCard(
                            title: "Programs",
                            subtitle: "\(TrainingProgram.programs.count) available",
                            icon: "list.bullet.rectangle",
                            color: .ncNeuralText
                        ) {
                            showingPrograms = true
                        }
                        
                        ActionCard(
                            title: "Games",
                            subtitle: "\(CognitiveGame.library.count) cognitive games",
                            icon: "brain.head.profile",
                            color: .ncNeuralText
                        ) {
                            showingGames = true
                        }
                        
                        ActionCard(
                            title: "History",
                            subtitle: "\(progress.totalSessions) sessions",
                            icon: "clock.arrow.circlepath",
                            color: .ncNeuralText
                        ) {
                            showingHistory = true
                        }
                    }
                    .padding(.horizontal)
                    
                    // Recent Activity
                    if let session = recentSession {
                        RecentSessionCard(session: session)
                            .padding(.horizontal)
                    }
                    
                    // Achievements Preview
                    let achievements = profileManager.loadAchievements()
                    let unlockedCount = achievements.filter { $0.isUnlocked }.count
                    if unlockedCount > 0 {
                        AchievementsPreview(achievements: achievements, unlockedCount: unlockedCount)
                            .padding(.horizontal)
                    }
                }
                .padding(.bottom, 30)
            }
        }
        .fullScreenCover(isPresented: $showingCircuitBuilder) {
            NavigationView {
                CircuitBuilderView()
                    .toolbar {
                        ToolbarItem(placement: .navigationBarLeading) {
                            Button(action: {
                                showingCircuitBuilder = false
                            }) {
                                HStack {
                                    Image(systemName: "chevron.left")
                                    Text("Back")
                                }
                                .foregroundColor(.ncNeuralSpark)
                            }
                        }
                    }
            }
        }
        .fullScreenCover(isPresented: $showingPrograms) {
            TrainingProgramsViewWithClose(isPresented: $showingPrograms)
        }
        .fullScreenCover(isPresented: $showingGames) {
            CognitiveGamesLibraryWithClose(isPresented: $showingGames)
        }
        .fullScreenCover(isPresented: $showingHistory) {
            TrainingHistoryViewWithClose(isPresented: $showingHistory)
        }
    }
}

// MARK: - Quick Stats View
struct QuickStatsView: View {
    let progress: UserProgress
    let recentSession: CircuitSession?
    
    var body: some View {
        HStack(spacing: 12) {
            StatMiniCard(
                value: String(format: "%.2f", progress.bestNSI),
                label: "Best NSI",
                icon: "flame.fill",
                color: .ncNeuralSpark
            )
            
            StatMiniCard(
                value: "\(progress.totalSessions)",
                label: "Sessions",
                icon: "figure.run",
                color: .ncNeuralText
            )
            
            StatMiniCard(
                value: String(format: "%.0f", progress.totalMinutes),
                label: "Minutes",
                icon: "clock.fill",
                color: .ncNeuralText
            )
        }
        .padding(.horizontal)
    }
}

struct StatMiniCard: View {
    let value: String
    let label: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
            
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            Text(label)
                .font(.caption2)
                .foregroundColor(.ncNeuralText)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color.ncNeuralPath.opacity(0.3))
        .cornerRadius(12)
    }
}

// MARK: - Action Card
struct ActionCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: icon)
                        .font(.title)
                        .foregroundColor(color)
                    
                    Spacer()
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.leading)
                    
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.ncNeuralText)
                        .multilineTextAlignment(.leading)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(
                LinearGradient(
                    colors: [Color.ncNeuralPath.opacity(0.4), Color.ncNeuralPath.opacity(0.2)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(color.opacity(0.3), lineWidth: 1)
            )
        }
    }
}

// MARK: - Recent Session Card
struct RecentSessionCard: View {
    let session: CircuitSession
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent Session")
                    .font(.headline)
                    .foregroundColor(.ncNeuralSpark)
                
                Spacer()
                
                Text(session.date, style: .relative)
                    .font(.caption)
                    .foregroundColor(.ncNeuralText)
            }
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(session.circuitName)
                        .font(.subheadline)
                        .foregroundColor(.white)
                        .fontWeight(.semibold)
                    
                    Text("\(session.roundsCompleted) rounds • \(String(format: "%.0f min", session.totalDuration / 60))")
                        .font(.caption)
                        .foregroundColor(.ncNeuralText)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("NSI")
                        .font(.caption2)
                        .foregroundColor(.ncNeuralPath)
                    
                    Text(String(format: "%.2f", session.metrics.neuroStaminaIndex))
                        .font(.title3)
                        .foregroundColor(.ncNeuralSpark)
                        .fontWeight(.bold)
                }
            }
        }
        .padding()
        .background(Color.ncNeuralPath.opacity(0.3))
        .cornerRadius(16)
    }
}

// MARK: - Achievements Preview
struct AchievementsPreview: View {
    let achievements: [Achievement]
    let unlockedCount: Int
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Achievements")
                    .font(.headline)
                    .foregroundColor(.ncNeuralSpark)
                
                Spacer()
                
                Text("\(unlockedCount)/\(achievements.count)")
                    .font(.subheadline)
                    .foregroundColor(.ncNeuralText)
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(achievements.prefix(5)) { achievement in
                        AchievementMiniBadge(achievement: achievement)
                    }
                }
                .padding(.horizontal, 4)
            }
        }
        .padding()
        .background(Color.ncNeuralPath.opacity(0.3))
        .cornerRadius(16)
    }
}

struct AchievementMiniBadge: View {
    let achievement: Achievement
    
    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: achievement.icon)
                .font(.title3)
                .foregroundColor(achievement.isUnlocked ? .ncNeuralSpark : .ncNeuralPath)
            
            Text(achievement.title)
                .font(.caption2)
                .foregroundColor(achievement.isUnlocked ? .white : .ncNeuralPath)
                .multilineTextAlignment(.center)
                .frame(width: 60)
        }
        .padding(8)
        .frame(width: 80, height: 80)
        .background(achievement.isUnlocked ? Color.ncNeuralSpark.opacity(0.2) : Color.ncNeuralPath.opacity(0.2))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(achievement.isUnlocked ? Color.ncNeuralSpark.opacity(0.5) : Color.ncNeuralPath.opacity(0.3), lineWidth: 1)
        )
    }
}