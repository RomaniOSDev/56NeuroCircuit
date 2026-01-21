//
//  FlowMathEngine.swift
//  56NeuroCircuit
//
//  Created by Роман Главацкий on 17.01.2026.
//

import Foundation

class FlowMathEngine: BaseCognitiveEngine, CognitiveEngine {
    
    func generateTask(difficulty: Difficulty, fatigueIndex: Double) -> (any CognitiveTask) {
        // Adapt difficulty based on fatigue
        let adaptedDifficulty = adaptDifficultyForFatigue(
            baseDifficulty: difficulty,
            fatigueIndex: fatigueIndex
        )
        
        // Generate task with adapted difficulty
        // For high fatigue, also reduce number of digits/complexity
        let fatigueFactor = min(fatigueIndex / 5.0, 1.0)
        
        return ArithmeticTask.generate(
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
            baseTime = 20.0
        case .hard:
            baseTime = 15.0
        }
        
        let timeMultiplier = getTimeMultiplierForFatigue(fatigueIndex: fatigueIndex)
        return baseTime * timeMultiplier
    }
}

// MARK: - Extended ArithmeticTask with fatigue support
extension ArithmeticTask {
    static func generate(difficulty: Difficulty, fatigueReduction: Double = 0.0) -> ArithmeticTask {
        var (range1, range2): (ClosedRange<Int>, ClosedRange<Int>)
        var operations: [Operation]
        
        // Apply fatigue reduction to range sizes
        let baseAdjustment: Int
        switch difficulty {
        case .hard:
            baseAdjustment = 30
        case .medium:
            baseAdjustment = 20
        case .easy:
            baseAdjustment = 10
        }
        let fatigueAdjustment = Int(Double(baseAdjustment) * fatigueReduction)
        
        switch difficulty {
        case .easy:
            range1 = 1...(20 - fatigueAdjustment)
            range2 = 1...(20 - fatigueAdjustment)
            operations = [.add, .subtract]
        case .medium:
            range1 = 10...(50 - fatigueAdjustment)
            range2 = 10...(50 - fatigueAdjustment)
            operations = [.add, .subtract, .multiply]
        case .hard:
            range1 = 20...(100 - fatigueAdjustment)
            range2 = 20...(100 - fatigueAdjustment)
            operations = [.add, .subtract, .multiply]
        }
        
        // Ensure ranges are valid
        range1 = max(range1.lowerBound, 1)...max(range1.upperBound, range1.lowerBound)
        range2 = max(range2.lowerBound, 1)...max(range2.upperBound, range2.lowerBound)
        
        return ArithmeticTask(
            difficulty: difficulty,
            operand1: Int.random(in: range1),
            operand2: Int.random(in: range2),
            operation: operations.randomElement() ?? .add
        )
    }
}