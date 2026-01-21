//
//  MemoryEngine.swift
//  56NeuroCircuit
//
//  Created by Роман Главацкий on 17.01.2026.
//

import Foundation

class MemoryEngine: BaseCognitiveEngine, CognitiveEngine {
    
    func generateTask(difficulty: Difficulty, fatigueIndex: Double) -> (any CognitiveTask) {
        let adaptedDifficulty = adaptDifficultyForFatigue(
            baseDifficulty: difficulty,
            fatigueIndex: fatigueIndex
        )
        
        return MemoryMatrixTask.generate(difficulty: adaptedDifficulty, fatigueIndex: fatigueIndex)
    }
    
    func getTimeLimit(difficulty: Difficulty, fatigueIndex: Double) -> TimeInterval {
        let baseTime: TimeInterval
        
        switch difficulty {
        case .easy:
            baseTime = 40.0
        case .medium:
            baseTime = 30.0
        case .hard:
            baseTime = 25.0
        }
        
        let timeMultiplier = getTimeMultiplierForFatigue(fatigueIndex: fatigueIndex)
        return baseTime * timeMultiplier
    }
}

struct MemoryMatrixTask: CognitiveTask {
    let id = UUID()
    let type: CognitiveTaskType = .memory
    let difficulty: Difficulty
    
    let gridSize: Int
    let highlightedPositions: [Int]
    let correctSequence: [Int]
    
    var question: String {
        "Remember the highlighted cells"
    }
    
    var correctAnswer: String {
        correctSequence.map { String($0) }.joined(separator: ",")
    }
    
    var options: [String]? {
        // Generate 4 sequences, one correct
        var sequences: [[Int]] = [correctSequence]
        
        while sequences.count < 4 {
            var randomSeq = highlightedPositions.shuffled()
            if !sequences.contains(where: { $0 == randomSeq }) {
                sequences.append(randomSeq)
            }
        }
        
        return sequences.shuffled().map { $0.map { String($0) }.joined(separator: ",") }
    }
    
    static func generate(difficulty: Difficulty, fatigueIndex: Double) -> MemoryMatrixTask {
        let fatigueReduction = min(fatigueIndex / 5.0, 0.5)
        
        let gridSize: Int
        let cellCount: Int
        
        switch difficulty {
        case .easy:
            gridSize = 3
            cellCount = max(2, Int(3.0 * (1.0 - fatigueReduction)))
        case .medium:
            gridSize = 4
            cellCount = max(3, Int(4.0 * (1.0 - fatigueReduction)))
        case .hard:
            gridSize = 5
            cellCount = max(4, Int(5.0 * (1.0 - fatigueReduction)))
        }
        
        let totalCells = gridSize * gridSize
        let positions = Array(0..<totalCells).shuffled().prefix(cellCount)
        let highlightedPositions = Array(positions)
        let correctSequence = highlightedPositions
        
        return MemoryMatrixTask(
            difficulty: difficulty,
            gridSize: gridSize,
            highlightedPositions: highlightedPositions,
            correctSequence: correctSequence
        )
    }
}