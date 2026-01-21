//
//  PhysicalActivity.swift
//  56NeuroCircuit
//
//  Created by Роман Главацкий on 17.01.2026.
//

import Foundation

enum PhysicalActivity: String, CaseIterable, Identifiable {
    case runningInPlace = "Running in Place"
    case burpees = "Burpees"
    case plank = "Plank"
    case squats = "Squats"
    case free = "Free"
    
    var id: String { rawValue }
    
    var description: String {
        switch self {
        case .runningInPlace:
            return "High-intensity running in place"
        case .burpees:
            return "Full-body explosive movement"
        case .plank:
            return "Core stability and endurance"
        case .squats:
            return "Lower body strength"
        case .free:
            return "External cardio (treadmill, bike, etc.)"
        }
    }
}

struct PhysicalBlock {
    let activity: PhysicalActivity
    let duration: TimeInterval // in seconds
    let intensity: Intensity?
    
    // For free mode: user-provided metrics
    let rpe: Int? // Rate of Perceived Exertion (1-10)
    let heartRate: Int? // Heart rate in BPM
    
    enum Intensity: String, CaseIterable {
        case low = "Low"
        case medium = "Medium"
        case high = "High"
    }
    
    init(activity: PhysicalActivity, duration: TimeInterval, intensity: Intensity? = nil, rpe: Int? = nil, heartRate: Int? = nil) {
        self.activity = activity
        self.duration = duration
        self.intensity = intensity
        self.rpe = rpe
        self.heartRate = heartRate
    }
}