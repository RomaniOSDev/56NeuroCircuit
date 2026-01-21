//
//  Achievement.swift
//  56NeuroCircuit
//
//  Created by Роман Главацкий on 17.01.2026.
//

import Foundation

struct Achievement: Identifiable, Codable {
    let id: String
    let title: String
    let description: String
    let icon: String
    let requirement: AchievementRequirement
    var isUnlocked: Bool
    var unlockedDate: Date?
    
    enum AchievementRequirement: Codable {
        case nsiThreshold(value: Double, afterMinutes: Double)
        case averageReactionTime(seconds: Double)
        case totalRounds(count: Int)
        case perfectRound(count: Int)
        case totalMinutes(duration: Double)
    }
}

extension Achievement {
    static let allAchievements: [Achievement] = [
        Achievement(
            id: "iron_will",
            title: "Iron Will",
            description: "Maintain NSI > 80% after 20 minutes of load",
            icon: "flame.fill",
            requirement: .nsiThreshold(value: 0.8, afterMinutes: 20.0),
            isUnlocked: false
        ),
        Achievement(
            id: "lightning_mind",
            title: "Lightning Mind",
            description: "Average reaction time < 2 seconds",
            icon: "bolt.fill",
            requirement: .averageReactionTime(seconds: 2.0),
            isUnlocked: false
        ),
        Achievement(
            id: "persistent",
            title: "Persistent",
            description: "Complete 50 rounds total",
            icon: "star.fill",
            requirement: .totalRounds(count: 50),
            isUnlocked: false
        ),
        Achievement(
            id: "perfect_streak",
            title: "Perfect Streak",
            description: "Complete 10 rounds with 100% accuracy",
            icon: "checkmark.circle.fill",
            requirement: .perfectRound(count: 10),
            isUnlocked: false
        ),
        Achievement(
            id: "marathon",
            title: "Marathon",
            description: "Train for more than 60 minutes total",
            icon: "figure.run",
            requirement: .totalMinutes(duration: 60.0),
            isUnlocked: false
        )
    ]
}

// MARK: - Achievement Checker
class AchievementChecker {
    static func checkAchievements(
        sessionMetrics: CircuitMetrics,
        sessionResults: [RoundResult],
        totalRounds: Int,
        totalMinutes: Double,
        currentUnlockedAchievements: [String]
    ) -> [Achievement] {
        var updatedAchievements = Achievement.allAchievements.map { achievement in
            var updated = achievement
            
            // Skip if already unlocked
            if currentUnlockedAchievements.contains(achievement.id) {
                updated.isUnlocked = true
                return updated
            }
            
            // Check requirement
            var shouldUnlock = false
            
            switch achievement.requirement {
            case .nsiThreshold(let value, let afterMinutes):
                if totalMinutes >= afterMinutes && sessionMetrics.neuroStaminaIndex >= value {
                    shouldUnlock = true
                }
                
            case .averageReactionTime(let seconds):
                let avgTime = sessionMetrics.reactionTimes.isEmpty ? 0 :
                    sessionMetrics.reactionTimes.reduce(0, +) / Double(sessionMetrics.reactionTimes.count)
                if avgTime > 0 && avgTime < seconds {
                    shouldUnlock = true
                }
                
            case .totalRounds(let count):
                if totalRounds >= count {
                    shouldUnlock = true
                }
                
            case .perfectRound(let count):
                // Count consecutive perfect rounds in session
                var perfectCount = 0
                for result in sessionResults.reversed() {
                    if result.cognitiveCorrect {
                        perfectCount += 1
                    } else {
                        break
                    }
                }
                if perfectCount >= count {
                    shouldUnlock = true
                }
                
            case .totalMinutes(let duration):
                if totalMinutes >= duration {
                    shouldUnlock = true
                }
            }
            
            if shouldUnlock {
                updated.isUnlocked = true
                updated.unlockedDate = Date()
            }
            
            return updated
        }
        
        return updatedAchievements
    }
}