//
//  CognitiveEngine.swift
//  56NeuroCircuit
//
//  Created by Роман Главацкий on 17.01.2026.
//

import Foundation

/// Protocol for cognitive task generation engines
protocol CognitiveEngine {
    /// Generate a task based on difficulty and fatigue level
    func generateTask(difficulty: Difficulty, fatigueIndex: Double) -> (any CognitiveTask)
    
    /// Adjust time limit based on difficulty and fatigue
    func getTimeLimit(difficulty: Difficulty, fatigueIndex: Double) -> TimeInterval
}

/// Base class for cognitive engines with adaptive difficulty
class BaseCognitiveEngine {
    /// Adapts base difficulty based on fatigue
    /// fatigueIndex: 0.0 (fresh) to high (tired)
    /// Returns adjusted difficulty multiplier (lower = easier when tired)
    func adaptDifficultyForFatigue(baseDifficulty: Difficulty, fatigueIndex: Double) -> Difficulty {
        // Adaptive strategy: Reduce difficulty when fatigued
        // OR keep difficulty but increase time limit (handled in getTimeLimit)
        
        let fatigueThreshold: Double = 3.0 // Start adapting after fatigue index 3
        
        guard fatigueIndex > fatigueThreshold else {
            return baseDifficulty
        }
        
        let fatigueFactor = min(fatigueIndex / 5.0, 1.0) // Max 100% difficulty reduction
        
        // Reduce difficulty by one level if fatigue is high enough
        if fatigueFactor > 0.6 {
            switch baseDifficulty {
            case .hard:
                return .medium
            case .medium:
                return .easy
            case .easy:
                return .easy // Can't go lower
            }
        }
        
        return baseDifficulty
    }
    
    /// Gets time limit multiplier based on fatigue
    /// Returns value > 1.0 when fatigued (more time given)
    func getTimeMultiplierForFatigue(fatigueIndex: Double) -> Double {
        let fatigueThreshold: Double = 2.0
        guard fatigueIndex > fatigueThreshold else {
            return 1.0
        }
        
        // Give up to 50% more time when fatigued
        let extraTime = min((fatigueIndex - fatigueThreshold) / 5.0, 0.5)
        return 1.0 + extraTime
    }
}