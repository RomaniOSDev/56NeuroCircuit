//
//  CircuitBuilderViewModel.swift
//  56NeuroCircuit
//
//  Created by Роман Главацкий on 17.01.2026.
//

import Foundation
import Combine

class CircuitBuilderViewModel: ObservableObject {
    @Published var selectedPhysicalActivity: PhysicalActivity = .runningInPlace
    @Published var physicalDuration: TimeInterval = 60.0
    @Published var physicalIntensity: PhysicalBlock.Intensity = .medium
    
    // For free mode
    @Published var rpeValue: Int = 5 // 1-10
    @Published var heartRateValue: String = ""
    
    @Published var selectedCognitiveType: CognitiveTaskType = .arithmetic
    @Published var cognitiveDifficulty: Difficulty = .medium
    
    @Published var rounds: [CircuitRound] = []
    
    var isFreeMode: Bool {
        selectedPhysicalActivity == .free
    }
    
    func addRound() {
        let physicalBlock: PhysicalBlock
        
        if selectedPhysicalActivity == .free {
            // For free mode, use RPE or heart rate (intensity is nil)
            let heartRate = heartRateValue.isEmpty ? nil : Int(heartRateValue)
            physicalBlock = PhysicalBlock(
                activity: selectedPhysicalActivity,
                duration: physicalDuration,
                intensity: nil,
                rpe: rpeValue,
                heartRate: heartRate
            )
        } else {
            // For other activities, use intensity
            physicalBlock = PhysicalBlock(
                activity: selectedPhysicalActivity,
                duration: physicalDuration,
                intensity: physicalIntensity
            )
        }
        
        let cognitiveBlock = CognitiveBlock(
            type: selectedCognitiveType,
            difficulty: cognitiveDifficulty,
            timeLimit: cognitiveDifficulty == .easy ? 30.0 : cognitiveDifficulty == .medium ? 20.0 : 15.0
        )
        
        let round = CircuitRound(physicalBlock: physicalBlock, cognitiveBlock: cognitiveBlock)
        rounds.append(round)
    }
    
    func removeRound(at index: Int) {
        guard index < rounds.count else { return }
        rounds.remove(at: index)
    }
    
    func buildCircuit(name: String) -> NeuroCircuit {
        return NeuroCircuit(name: name, rounds: rounds)
    }
    
    func clearAll() {
        rounds.removeAll()
    }
}