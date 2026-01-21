//
//  PatternEngine.swift
//  56NeuroCircuit
//
//  Created by Роман Главацкий on 17.01.2026.
//

import Foundation

class PatternEngine: BaseCognitiveEngine, CognitiveEngine {
    
    func generateTask(difficulty: Difficulty, fatigueIndex: Double) -> (any CognitiveTask) {
        // Adapt difficulty based on fatigue
        let adaptedDifficulty = adaptDifficultyForFatigue(
            baseDifficulty: difficulty,
            fatigueIndex: fatigueIndex
        )
        
        let fatigueFactor = min(fatigueIndex / 5.0, 1.0)
        
        return SequenceTask.generate(
            difficulty: adaptedDifficulty,
            fatigueReduction: fatigueFactor
        )
    }
    
    func getTimeLimit(difficulty: Difficulty, fatigueIndex: Double) -> TimeInterval {
        let baseTime: TimeInterval
        
        switch difficulty {
        case .easy:
            baseTime = 30.0
        case .medium:
            baseTime = 25.0
        case .hard:
            baseTime = 20.0
        }
        
        let timeMultiplier = getTimeMultiplierForFatigue(fatigueIndex: fatigueIndex)
        return baseTime * timeMultiplier
    }
}

// MARK: - Extended SequenceTask with fatigue support
extension SequenceTask {
    static func generate(difficulty: Difficulty, fatigueReduction: Double = 0.0) -> SequenceTask {
        var pattern: [Int]
        var next: Int
        
        // Reduce pattern complexity when fatigued
        let fatigueAdjustment = Int(fatigueReduction * 2) // Reduce pattern length by up to 2
        
        switch difficulty {
        case .easy:
            // Simple arithmetic progression (shorter when fatigued)
            let start = Int.random(in: 1...10)
            let step = Int.random(in: 2...5)
            let patternLength = max(3 - fatigueAdjustment, 2)
            pattern = (0..<patternLength).map { start + step * $0 }
            next = start + step * patternLength
        case .medium:
            // Geometric or more complex
            let start = Int.random(in: 1...10)
            let multiplier = Int.random(in: 2...4)
            let patternLength = max(3 - fatigueAdjustment, 2)
            pattern = (0..<patternLength).map { 
                let power = $0
                return start * Int(pow(Double(multiplier), Double(power)))
            }
            next = start * Int(pow(Double(multiplier), Double(patternLength)))
        case .hard:
            // Alternating pattern (simpler when fatigued)
            let a = Int.random(in: 1...10)
            let b = Int.random(in: 1...10)
            if fatigueAdjustment >= 1 {
                // Simpler pattern when tired
                pattern = [a, a + b]
                next = a + b * 2
            } else {
                pattern = [a, b, a * 2, b * 2]
                next = a * 3
            }
        }
        
        return SequenceTask(difficulty: difficulty, sequence: pattern, answer: next)
    }
}

// MARK: - Engine Factory
class CognitiveEngineFactory {
    static func engine(for type: CognitiveTaskType) -> CognitiveEngine {
        switch type {
        case .arithmetic:
            return FlowMathEngine()
        case .sequences:
            return PatternEngine()
        case .reaction:
            return StroopEngine()
        case .memory:
            return MemoryEngine()
        }
    }
}