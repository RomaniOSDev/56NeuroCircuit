//
//  TrainingProgram.swift
//  56NeuroCircuit
//
//  Created by Роман Главацкий on 17.01.2026.
//

import Foundation

struct TrainingProgram: Identifiable {
    let id = UUID()
    let name: String
    let description: String
    let difficulty: FitnessLevel
    let duration: Int // days
    let rounds: [ProgramRound]
    let icon: String
    
    struct ProgramRound {
        let physicalActivity: PhysicalActivity
        let physicalDuration: TimeInterval
        let physicalIntensity: PhysicalBlock.Intensity?
        let cognitiveType: CognitiveTaskType
        let cognitiveDifficulty: Difficulty
        let restDuration: TimeInterval
    }
}

extension TrainingProgram {
    static let programs: [TrainingProgram] = [
        TrainingProgram(
            name: "Beginner's Path",
            description: "Perfect for starting your neuro-circuit journey. Builds endurance gradually.",
            difficulty: .beginner,
            duration: 7,
            rounds: [
                TrainingProgram.ProgramRound(
                    physicalActivity: .runningInPlace,
                    physicalDuration: 30,
                    physicalIntensity: .low,
                    cognitiveType: .arithmetic,
                    cognitiveDifficulty: .easy,
                    restDuration: 15
                ),
                TrainingProgram.ProgramRound(
                    physicalActivity: .squats,
                    physicalDuration: 30,
                    physicalIntensity: .low,
                    cognitiveType: .sequences,
                    cognitiveDifficulty: .easy,
                    restDuration: 15
                )
            ],
            icon: "figure.walk"
        ),
        TrainingProgram(
            name: "Intermediate Challenge",
            description: "Balanced mix of physical and cognitive load. For those ready to push harder.",
            difficulty: .intermediate,
            duration: 14,
            rounds: [
                TrainingProgram.ProgramRound(
                    physicalActivity: .burpees,
                    physicalDuration: 45,
                    physicalIntensity: .medium,
                    cognitiveType: .arithmetic,
                    cognitiveDifficulty: .medium,
                    restDuration: 10
                ),
                TrainingProgram.ProgramRound(
                    physicalActivity: .plank,
                    physicalDuration: 60,
                    physicalIntensity: .medium,
                    cognitiveType: .sequences,
                    cognitiveDifficulty: .medium,
                    restDuration: 10
                ),
                TrainingProgram.ProgramRound(
                    physicalActivity: .runningInPlace,
                    physicalDuration: 60,
                    physicalIntensity: .high,
                    cognitiveType: .arithmetic,
                    cognitiveDifficulty: .hard,
                    restDuration: 10
                )
            ],
            icon: "flame.fill"
        ),
        TrainingProgram(
            name: "Advanced Endurance",
            description: "High-intensity circuit for experienced athletes. Tests your limits.",
            difficulty: .advanced,
            duration: 21,
            rounds: [
                TrainingProgram.ProgramRound(
                    physicalActivity: .burpees,
                    physicalDuration: 60,
                    physicalIntensity: .high,
                    cognitiveType: .arithmetic,
                    cognitiveDifficulty: .hard,
                    restDuration: 5
                ),
                TrainingProgram.ProgramRound(
                    physicalActivity: .plank,
                    physicalDuration: 90,
                    physicalIntensity: .high,
                    cognitiveType: .sequences,
                    cognitiveDifficulty: .hard,
                    restDuration: 5
                ),
                TrainingProgram.ProgramRound(
                    physicalActivity: .runningInPlace,
                    physicalDuration: 90,
                    physicalIntensity: .high,
                    cognitiveType: .arithmetic,
                    cognitiveDifficulty: .hard,
                    restDuration: 5
                ),
                TrainingProgram.ProgramRound(
                    physicalActivity: .squats,
                    physicalDuration: 60,
                    physicalIntensity: .high,
                    cognitiveType: .sequences,
                    cognitiveDifficulty: .hard,
                    restDuration: 5
                )
            ],
            icon: "bolt.fill"
        ),
        TrainingProgram(
            name: "Free Mode Explorer",
            description: "Flexible program using free mode. Perfect for outdoor training.",
            difficulty: .intermediate,
            duration: 10,
            rounds: [
                TrainingProgram.ProgramRound(
                    physicalActivity: .free,
                    physicalDuration: 120,
                    physicalIntensity: nil,
                    cognitiveType: .arithmetic,
                    cognitiveDifficulty: .medium,
                    restDuration: 20
                ),
                TrainingProgram.ProgramRound(
                    physicalActivity: .free,
                    physicalDuration: 180,
                    physicalIntensity: nil,
                    cognitiveType: .sequences,
                    cognitiveDifficulty: .medium,
                    restDuration: 20
                )
            ],
            icon: "figure.outdoor.cycle"
        )
    ]
}