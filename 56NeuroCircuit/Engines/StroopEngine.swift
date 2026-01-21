//
//  StroopEngine.swift
//  56NeuroCircuit
//
//  Created by Роман Главацкий on 17.01.2026.
//

import Foundation

class StroopEngine: BaseCognitiveEngine, CognitiveEngine {
    
    func generateTask(difficulty: Difficulty, fatigueIndex: Double) -> (any CognitiveTask) {
        let adaptedDifficulty = adaptDifficultyForFatigue(
            baseDifficulty: difficulty,
            fatigueIndex: fatigueIndex
        )
        
        return StroopTask.generate(difficulty: adaptedDifficulty)
    }
    
    func getTimeLimit(difficulty: Difficulty, fatigueIndex: Double) -> TimeInterval {
        let baseTime: TimeInterval
        
        switch difficulty {
        case .easy:
            baseTime = 25.0
        case .medium:
            baseTime = 20.0
        case .hard:
            baseTime = 15.0
        }
        
        let timeMultiplier = getTimeMultiplierForFatigue(fatigueIndex: fatigueIndex)
        return baseTime * timeMultiplier
    }
}

struct StroopTask: CognitiveTask {
    let id = UUID()
    let type: CognitiveTaskType = .reaction
    let difficulty: Difficulty
    
    let word: String
    let wordColor: ColorName
    let correctColor: ColorName
    
    enum ColorName: String, CaseIterable {
        case red = "Red"
        case blue = "Blue"
        case green = "Green"
        case yellow = "Yellow"
        case purple = "Purple"
        case orange = "Orange"
    }
    
    var question: String {
        word
    }
    
    var correctAnswer: String {
        wordColor.rawValue
    }
    
    var options: [String]? {
        var colors = ColorName.allCases
        colors.shuffle()
        return Array(colors.prefix(4)).map { $0.rawValue }
    }
    
    static func generate(difficulty: Difficulty) -> StroopTask {
        let colors = ColorName.allCases
        let wordColor = colors.randomElement()!
        
        // For easy: word matches color (congruent)
        // For medium/hard: word doesn't match color (incongruent)
        let word: String
        if difficulty == .easy {
            word = wordColor.rawValue
        } else {
            let otherColors = colors.filter { $0 != wordColor }
            word = otherColors.randomElement()!.rawValue
        }
        
        return StroopTask(
            difficulty: difficulty,
            word: word,
            wordColor: wordColor,
            correctColor: wordColor
        )
    }
}