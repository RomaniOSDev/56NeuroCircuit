//
//  ActiveCircuitViewModel.swift
//  56NeuroCircuit
//
//  Created by Роман Главацкий on 17.01.2026.
//

import Foundation
import Combine
import SwiftUI

class ActiveCircuitViewModel: ObservableObject {
    @Published var currentPhase: CircuitPhase = .physical
    @Published var currentRoundIndex: Int = 0
    @Published var physicalTimeRemaining: TimeInterval = 0
    @Published var cognitiveTimeRemaining: TimeInterval = 0
    @Published var restTimeRemaining: TimeInterval = 0
    
    @Published var currentTask: (any CognitiveTask)?
    @Published var currentOptions: [String] = []
    @Published var correctAnswer: String = ""
    @Published var selectedAnswer: String?
    @Published var showingResult: Bool = false
    @Published var isCorrect: Bool = false
    
    // For free mode: user-provided metrics during physical phase
    @Published var currentRPE: Int? = nil
    @Published var currentHeartRate: String = ""
    @Published var showingInputDialog: Bool = false
    
    @Published var metrics = CircuitMetrics()
    @Published var roundResults: [RoundResult] = []
    @Published var newAchievements: [Achievement] = []
    
    private var physicalTimer: Timer?
    private var cognitiveTimer: Timer?
    private var restTimer: Timer?
    
    private var currentAdaptiveTimeLimit: TimeInterval = 0
    private let storage = ProgressStorage()
    
    let circuit: NeuroCircuit
    
    init(circuit: NeuroCircuit) {
        self.circuit = circuit
        self.currentRoundIndex = 0
        startRound()
    }
    
    var currentRound: CircuitRound? {
        guard currentRoundIndex < circuit.rounds.count else { return nil }
        return circuit.rounds[currentRoundIndex]
    }
    
    var isCompleted: Bool {
        currentRoundIndex >= circuit.rounds.count && currentPhase == .completed
    }
    
    var progress: Double {
        guard !circuit.rounds.isEmpty else { return 0 }
        return Double(currentRoundIndex) / Double(circuit.rounds.count)
    }
    
    var targetHeartRate: Double {
        guard let round = currentRound else { return 0 }
        
        // For free mode, use RPE or heart rate from input
        if round.physicalBlock.activity == .free {
            if let heartRate = Int(currentHeartRate) {
                // Normalize heart rate (assuming max ~200 BPM)
                return min(Double(heartRate) / 200.0, 0.95)
            } else if let rpe = currentRPE {
                // RPE 1-10 mapped to 0.4-0.95
                return 0.4 + (Double(rpe - 1) / 9.0 * 0.55)
            } else {
                // Default if no input yet
                return 0.6
            }
        }
        
        // For other activities, use intensity
        guard let intensity = round.physicalBlock.intensity else { return 0.6 }
        let base = intensity == .high ? 0.9 : 
                   intensity == .medium ? 0.75 : 0.6
        return min(base + (Double(currentRoundIndex) * 0.02), 0.95)
    }
    
    var isFreeMode: Bool {
        currentRound?.physicalBlock.activity == .free
    }
    
    func startRound() {
        guard let round = currentRound else {
            completeCircuit()
            return
        }
        
        currentPhase = .physical
        physicalTimeRemaining = round.physicalBlock.duration
        
        // Reset free mode metrics
        currentRPE = nil
        currentHeartRate = ""
        
        // For free mode, show input dialog
        if round.physicalBlock.activity == .free {
            showingInputDialog = true
        }
        
        startPhysicalTimer()
    }
    
    func saveFreeModeMetrics(rpe: Int?, heartRate: String?) {
        currentRPE = rpe
        currentHeartRate = heartRate ?? ""
        showingInputDialog = false
    }
    
    private func startPhysicalTimer() {
        physicalTimer?.invalidate()
        physicalTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.physicalTimeRemaining -= 0.1
            
            if self.physicalTimeRemaining <= 0 {
                self.physicalTimer?.invalidate()
                self.startCognitivePhase()
            }
        }
    }
    
    private func startCognitivePhase() {
        guard let round = currentRound else { return }
        
        currentPhase = .cognitive
        
        // Reset state
        selectedAnswer = nil
        showingResult = false
        currentOptions = []
        correctAnswer = ""
        
        // Use CognitiveEngine with adaptive difficulty based on fatigue
        let engine = CognitiveEngineFactory.engine(for: round.cognitiveBlock.type)
        
        // Generate task with fatigue adaptation
        let newTask = engine.generateTask(
            difficulty: round.cognitiveBlock.difficulty,
            fatigueIndex: metrics.fatigueIndex
        )
        currentTask = newTask
        
        // Store options and correct answer separately to keep them stable
        currentOptions = newTask.options ?? []
        correctAnswer = newTask.correctAnswer
        
        // Get adaptive time limit (may be extended when fatigued)
        currentAdaptiveTimeLimit = engine.getTimeLimit(
            difficulty: round.cognitiveBlock.difficulty,
            fatigueIndex: metrics.fatigueIndex
        )
        cognitiveTimeRemaining = currentAdaptiveTimeLimit
        
        cognitiveTimer?.invalidate()
        cognitiveTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.cognitiveTimeRemaining -= 0.1
            
            if self.cognitiveTimeRemaining <= 0 {
                self.cognitiveTimer?.invalidate()
                self.handleTimeout()
            }
        }
    }
    
    func submitAnswer(_ answer: String) {
        guard !showingResult, !correctAnswer.isEmpty else { return }
        
        cognitiveTimer?.invalidate()
        let reactionTime = currentRound!.cognitiveBlock.timeLimit - cognitiveTimeRemaining
        isCorrect = answer == correctAnswer
        
        showingResult = true
        
        // Update metrics
        metrics.reactionTimes.append(reactionTime)
        if isCorrect {
            let accuracy = Double(metrics.reactionTimes.count - 1) / Double(max(metrics.reactionTimes.count, 1))
            metrics.accuracyRate = (metrics.accuracyRate + accuracy) / 2.0
        }
        
        // Save round result
        let heartRate = currentHeartRate.isEmpty ? nil : Int(currentHeartRate)
        let result = RoundResult(
            roundId: currentRound!.id,
            physicalDuration: currentRound!.physicalBlock.duration,
            cognitiveTime: reactionTime,
            cognitiveCorrect: isCorrect,
            reactionTime: reactionTime,
            rpe: currentRPE,
            heartRate: heartRate
        )
        roundResults.append(result)
        
        // Update cognitive score (use adaptive time limit)
        let speedBonus = max(0, 1.0 - (reactionTime / currentAdaptiveTimeLimit))
        metrics.cognitiveScore = (metrics.cognitiveScore * Double(roundResults.count - 1) + (isCorrect ? 1.0 : 0.0) * speedBonus) / Double(roundResults.count)
        
        // Update fatigue index
        metrics.fatigueIndex += 0.1
        if !isCorrect {
            metrics.fatigueIndex += 0.2
        }
        
        // Move to rest after delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            self?.startRestPhase()
        }
    }
    
    private func handleTimeout() {
        showingResult = true
        isCorrect = false
        
        let heartRate = currentHeartRate.isEmpty ? nil : Int(currentHeartRate)
        let result = RoundResult(
            roundId: currentRound!.id,
            physicalDuration: currentRound!.physicalBlock.duration,
            cognitiveTime: nil,
            cognitiveCorrect: false,
            reactionTime: nil,
            rpe: currentRPE,
            heartRate: heartRate
        )
        roundResults.append(result)
        
        metrics.fatigueIndex += 0.3
        metrics.cognitiveScore = metrics.cognitiveScore * Double(roundResults.count - 1) / Double(roundResults.count)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            self?.startRestPhase()
        }
    }
    
    private func startRestPhase() {
        guard let round = currentRound else { return }
        
        currentPhase = .rest
        restTimeRemaining = round.restDuration
        
        restTimer?.invalidate()
        restTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.restTimeRemaining -= 0.1
            
            if self.restTimeRemaining <= 0 {
                self.restTimer?.invalidate()
                self.currentRoundIndex += 1
                self.startRound()
            }
        }
    }
    
    private func completeCircuit() {
        currentPhase = .completed
        physicalTimer?.invalidate()
        cognitiveTimer?.invalidate()
        restTimer?.invalidate()
        
        // Save session and check achievements
        saveSessionAndCheckAchievements()
    }
    
    private func saveSessionAndCheckAchievements() {
        // Calculate total duration
        let totalDuration = circuit.rounds.reduce(0.0) { total, round in
            total + round.physicalBlock.duration + round.cognitiveBlock.timeLimit + round.restDuration
        }
        
        // Create session
        let session = CircuitSession(
            id: UUID(),
            circuitName: circuit.name,
            date: Date(),
            metrics: metrics,
            results: roundResults,
            totalDuration: totalDuration,
            roundsCompleted: roundResults.count
        )
        
        // Load current progress
        var progress = storage.loadProgress()
        
        // Update progress
        storage.updateProgress(from: session, results: roundResults)
        
        // Check achievements
        let updatedAchievements = AchievementChecker.checkAchievements(
            sessionMetrics: metrics,
            sessionResults: roundResults,
            totalRounds: progress.totalRounds + roundResults.count,
            totalMinutes: progress.totalMinutes + (totalDuration / 60.0),
            currentUnlockedAchievements: progress.unlockedAchievements
        )
        
        // Find newly unlocked achievements
        let previousUnlocked = Set(progress.unlockedAchievements)
        newAchievements = updatedAchievements.filter { achievement in
            achievement.isUnlocked && !previousUnlocked.contains(achievement.id)
        }
        
        // Update unlocked achievements list
        progress.unlockedAchievements = updatedAchievements
            .filter { $0.isUnlocked }
            .map { $0.id }
        
        // Save achievements
        storage.saveAchievements(updatedAchievements)
        storage.saveProgress(progress)
    }
    
    deinit {
        physicalTimer?.invalidate()
        cognitiveTimer?.invalidate()
        restTimer?.invalidate()
    }
}