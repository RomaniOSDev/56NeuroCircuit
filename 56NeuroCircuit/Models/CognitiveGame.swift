//
//  CognitiveGame.swift
//  56NeuroCircuit
//
//  Created by Роман Главацкий on 17.01.2026.
//

import Foundation

struct CognitiveGame: Identifiable {
    let id = UUID()
    let name: String
    let description: String
    let icon: String
    let skill: String
    let difficulty: Difficulty
    let category: GameCategory
    
    enum GameCategory: String, CaseIterable {
        case math = "Math"
        case memory = "Memory"
        case reaction = "Reaction"
        case pattern = "Pattern"
    }
}

extension CognitiveGame {
    static let library: [CognitiveGame] = [
        CognitiveGame(
            name: "FlowMath",
            description: "Quick arithmetic with falling numbers. Calculate the sum or difference as numbers cascade down the screen.",
            icon: "number.circle.fill",
            skill: "Mental Calculation Speed",
            difficulty: .medium,
            category: .math
        ),
        CognitiveGame(
            name: "Pattern Lock",
            description: "Remember and repeat a sequence of taps, similar to a phone unlock pattern. Start with 3 nodes and progress to longer sequences.",
            icon: "lock.shield",
            skill: "Visual Memory & Sequencing",
            difficulty: .medium,
            category: .pattern
        ),
        CognitiveGame(
            name: "Stroop Challenge",
            description: "Name the color of the word, not the word itself. Classic interference test that challenges reading vs. visual processing.",
            icon: "eye.fill",
            skill: "Inhibitory Control",
            difficulty: .hard,
            category: .reaction
        ),
        CognitiveGame(
            name: "Spatial Memory",
            description: "Remember the positions of objects on a grid. Observe highlighted cells, then tap them in the correct order.",
            icon: "square.grid.3x3.fill",
            skill: "Spatial Working Memory",
            difficulty: .easy,
            category: .memory
        ),
        CognitiveGame(
            name: "Number Sequence",
            description: "Complete arithmetic and geometric progressions. Identify the pattern and find the missing number.",
            icon: "list.number",
            skill: "Pattern Recognition",
            difficulty: .medium,
            category: .pattern
        ),
        CognitiveGame(
            name: "Reaction Time",
            description: "Tap when you see the target signal. Tests pure reaction speed under time pressure.",
            icon: "timer",
            skill: "Response Time",
            difficulty: .easy,
            category: .reaction
        ),
        CognitiveGame(
            name: "Memory Matrix",
            description: "Memorize a grid of colored cells and recreate the pattern after a brief delay.",
            icon: "square.grid.2x2.fill",
            skill: "Visual Memory",
            difficulty: .medium,
            category: .memory
        ),
        CognitiveGame(
            name: "Quick Math",
            description: "Solve arithmetic problems under time pressure. Operations get faster as you progress.",
            icon: "plus.forwardslash.minus",
            skill: "Calculation Speed",
            difficulty: .easy,
            category: .math
        )
    ]
}

