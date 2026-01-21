//
//  ProgressStorage.swift
//  56NeuroCircuit
//
//  Created by Роман Главацкий on 17.01.2026.
//

import Foundation
import Combine

struct CircuitSession: Codable {
    let id: UUID
    let circuitName: String
    let date: Date
    let metrics: CircuitMetrics
    let results: [RoundResult]
    let totalDuration: TimeInterval
    let roundsCompleted: Int
}

struct UserProgress: Codable {
    var totalRounds: Int = 0
    var totalMinutes: Double = 0.0
    var totalSessions: Int = 0
    var bestNSI: Double = 0.0
    var averageReactionTime: Double = 0.0
    var unlockedAchievements: [String] = []
    var sessions: [CircuitSession] = []
    
    // Per-game statistics
    var gameStats: [String: GameStatistics] = [:] // Key: CognitiveTaskType.rawValue
    
    struct GameStatistics: Codable {
        var gamesPlayed: Int = 0
        var correctAnswers: Int = 0
        var averageTime: Double = 0.0
        var bestScore: Double = 0.0
    }
}

class ProgressStorage: ObservableObject {
    private let userDefaults = UserDefaults.standard
    private let progressKey = "neuro_circuit_progress"
    private let achievementsKey = "neuro_circuit_achievements"
    
    // MARK: - Save/Load Progress
    func saveProgress(_ progress: UserProgress) {
        if let encoded = try? JSONEncoder().encode(progress) {
            userDefaults.set(encoded, forKey: progressKey)
        }
    }
    
    func loadProgress() -> UserProgress {
        guard let data = userDefaults.data(forKey: progressKey),
              let progress = try? JSONDecoder().decode(UserProgress.self, from: data) else {
            return UserProgress()
        }
        return progress
    }
    
    // MARK: - Save/Load Achievements
    func saveAchievements(_ achievements: [Achievement]) {
        if let encoded = try? JSONEncoder().encode(achievements) {
            userDefaults.set(encoded, forKey: achievementsKey)
        }
    }
    
    func loadAchievements() -> [Achievement] {
        guard let data = userDefaults.data(forKey: achievementsKey),
              let achievements = try? JSONDecoder().decode([Achievement].self, from: data) else {
            return Achievement.allAchievements
        }
        return achievements
    }
    
    // MARK: - Update Progress from Session
    func updateProgress(from session: CircuitSession, results: [RoundResult]) {
        var progress = loadProgress()
        
        // Update totals
        progress.totalSessions += 1
        progress.totalRounds += session.roundsCompleted
        progress.totalMinutes += session.totalDuration / 60.0 // Convert to minutes
        
        // Update best NSI
        if session.metrics.neuroStaminaIndex > progress.bestNSI {
            progress.bestNSI = session.metrics.neuroStaminaIndex
        }
        
        // Update average reaction time
        let sessionAvgTime = session.metrics.reactionTimes.isEmpty ? 0 :
            session.metrics.reactionTimes.reduce(0, +) / Double(session.metrics.reactionTimes.count)
        
        if sessionAvgTime > 0 {
            let totalTime = progress.averageReactionTime * Double(progress.totalSessions - 1)
            progress.averageReactionTime = (totalTime + sessionAvgTime) / Double(progress.totalSessions)
        }
        
        // Update game statistics
        for result in results {
            // This would need to track which game type was used
            // For now, we'll aggregate all cognitive tasks
        }
        
        // Save session
        progress.sessions.append(session)
        
        // Keep only last 100 sessions to prevent storage bloat
        if progress.sessions.count > 100 {
            progress.sessions.removeFirst(progress.sessions.count - 100)
        }
        
        saveProgress(progress)
    }
    
    // MARK: - Clear History
    func clearHistory() {
        userDefaults.removeObject(forKey: progressKey)
        userDefaults.removeObject(forKey: achievementsKey)
    }
}

// MARK: - Codable Extensions for Models
extension CircuitMetrics: Codable {
    enum CodingKeys: String, CodingKey {
        case physicalScore, cognitiveScore, fatigueIndex, reactionTimes, accuracyRate
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        physicalScore = try container.decode(Double.self, forKey: .physicalScore)
        cognitiveScore = try container.decode(Double.self, forKey: .cognitiveScore)
        fatigueIndex = try container.decode(Double.self, forKey: .fatigueIndex)
        reactionTimes = try container.decode([TimeInterval].self, forKey: .reactionTimes)
        accuracyRate = try container.decode(Double.self, forKey: .accuracyRate)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(physicalScore, forKey: .physicalScore)
        try container.encode(cognitiveScore, forKey: .cognitiveScore)
        try container.encode(fatigueIndex, forKey: .fatigueIndex)
        try container.encode(reactionTimes, forKey: .reactionTimes)
        try container.encode(accuracyRate, forKey: .accuracyRate)
    }
}

extension RoundResult: Codable {
    enum CodingKeys: String, CodingKey {
        case roundId, physicalDuration, cognitiveTime, cognitiveCorrect, reactionTime, rpe, heartRate
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        roundId = try container.decode(UUID.self, forKey: .roundId)
        physicalDuration = try container.decode(TimeInterval.self, forKey: .physicalDuration)
        cognitiveTime = try container.decodeIfPresent(TimeInterval.self, forKey: .cognitiveTime)
        cognitiveCorrect = try container.decode(Bool.self, forKey: .cognitiveCorrect)
        reactionTime = try container.decodeIfPresent(TimeInterval.self, forKey: .reactionTime)
        rpe = try container.decodeIfPresent(Int.self, forKey: .rpe)
        heartRate = try container.decodeIfPresent(Int.self, forKey: .heartRate)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(roundId, forKey: .roundId)
        try container.encode(physicalDuration, forKey: .physicalDuration)
        try container.encodeIfPresent(cognitiveTime, forKey: .cognitiveTime)
        try container.encode(cognitiveCorrect, forKey: .cognitiveCorrect)
        try container.encodeIfPresent(reactionTime, forKey: .reactionTime)
        try container.encodeIfPresent(rpe, forKey: .rpe)
        try container.encodeIfPresent(heartRate, forKey: .heartRate)
    }
}
