//
//  Circuit.swift
//  56NeuroCircuit
//
//  Created by Роман Главацкий on 17.01.2026.
//

import Foundation

enum CircuitPhase: String {
    case physical = "Physical"
    case cognitive = "Cognitive"
    case rest = "Rest"
    case completed = "Completed"
}

struct CircuitRound {
    let id: UUID
    let physicalBlock: PhysicalBlock
    let cognitiveBlock: CognitiveBlock
    let restDuration: TimeInterval
    
    init(physicalBlock: PhysicalBlock, cognitiveBlock: CognitiveBlock, restDuration: TimeInterval = 10.0) {
        self.id = UUID()
        self.physicalBlock = physicalBlock
        self.cognitiveBlock = cognitiveBlock
        self.restDuration = restDuration
    }
}

struct NeuroCircuit {
    let id: UUID
    let name: String
    let rounds: [CircuitRound]
    let createdAt: Date
    
    init(name: String, rounds: [CircuitRound]) {
        self.id = UUID()
        self.name = name
        self.rounds = rounds
        self.createdAt = Date()
    }
    
    var totalDuration: TimeInterval {
        rounds.reduce(0) { total, round in
            total + round.physicalBlock.duration + round.cognitiveBlock.timeLimit + round.restDuration
        }
    }
}

// MARK: - Circuit Session Metrics
struct CircuitMetrics {
    var physicalScore: Double = 0.0 // 0.0 - 1.0
    var cognitiveScore: Double = 0.0 // 0.0 - 1.0
    var fatigueIndex: Double = 0.0 // Increases with fatigue
    var reactionTimes: [TimeInterval] = []
    var accuracyRate: Double = 0.0
    
    /// Neuro-Stamina Index: (cognitiveScore * 0.7) / (fatigueIndex * 0.3 + 0.1)
    var neuroStaminaIndex: Double {
        guard fatigueIndex > 0 else { return cognitiveScore * 0.7 }
        return (cognitiveScore * 0.7) / (fatigueIndex * 0.3 + 0.1)
    }
}

struct RoundResult {
    let roundId: UUID
    let physicalDuration: TimeInterval
    let cognitiveTime: TimeInterval?
    let cognitiveCorrect: Bool
    let reactionTime: TimeInterval?
    
    // Free mode metrics
    let rpe: Int? // Rate of Perceived Exertion (1-10)
    let heartRate: Int? // Heart rate in BPM
}

extension NeuroCircuit: Identifiable {}