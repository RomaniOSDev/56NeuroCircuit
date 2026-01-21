//
//  StandaloneGameView.swift
//  56NeuroCircuit
//
//  Created by Роман Главацкий on 17.01.2026.
//

import SwiftUI
import Combine

struct StandaloneGameView: View {
    let game: CognitiveGame
    @Environment(\.dismiss) var dismiss
    @StateObject private var gameViewModel = StandaloneGameViewModel()
    @State private var selectedDifficulty: Difficulty = .medium
    
    var body: some View {
        ZStack {
            Color.ncNeuralDark.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .foregroundColor(.ncNeuralText)
                            .font(.title2)
                    }
                    
                    Spacer()
                    
                    Text(game.name)
                        .font(.title2)
                        .foregroundColor(.ncNeuralSpark)
                        .fontWeight(.semibold)
                    
                    Spacer()
                    
                    // Score
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("Score")
                            .font(.caption2)
                            .foregroundColor(.ncNeuralText)
                        Text("\(gameViewModel.score)")
                            .font(.headline)
                            .foregroundColor(.ncNeuralSpark)
                    }
                }
                .padding()
                
                // Difficulty selector
                if !gameViewModel.isPlaying {
                    VStack(spacing: 16) {
                        Text("Select Difficulty")
                            .font(.headline)
                            .foregroundColor(.ncNeuralText)
                        
                        Picker("Difficulty", selection: $selectedDifficulty) {
                            ForEach(Difficulty.allCases, id: \.self) { difficulty in
                                Text(difficulty.rawValue).tag(difficulty)
                            }
                        }
                        .pickerStyle(.segmented)
                        
                        Button(action: {
                            gameViewModel.startGame(gameType: gameType, difficulty: selectedDifficulty)
                        }) {
                            Text("Start Game")
                                .font(.headline)
                                .foregroundColor(.ncNeuralDark)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.ncNeuralSpark)
                                .cornerRadius(12)
                        }
                    }
                    .padding()
                }
                
                // Game view
                if gameViewModel.isPlaying {
                    GamePlayView(viewModel: gameViewModel)
                }
                
                Spacer()
            }
        }
        .navigationBarHidden(true)
    }
    
    private var gameType: CognitiveTaskType {
        // Map game name to specific task type
        switch game.name {
        case "FlowMath", "Quick Math":
            return .arithmetic
        case "Number Sequence", "Pattern Lock":
            return .sequences
        case "Stroop Challenge", "Reaction Time":
            return .reaction
        case "Spatial Memory", "Memory Matrix":
            return .memory
        default:
            // Fallback to category
            switch game.category {
            case .math:
                return .arithmetic
            case .pattern:
                return .sequences
            case .reaction:
                return .reaction
            case .memory:
                return .memory
            }
        }
    }
}

// MARK: - Game Play View
struct GamePlayView: View {
    @ObservedObject var viewModel: StandaloneGameViewModel
    
    var body: some View {
        VStack(spacing: 30) {
            // Timer and score
            HStack {
                // Timer
                ZStack {
                    Circle()
                        .stroke(Color.ncNeuralPath, lineWidth: 4)
                        .frame(width: 80, height: 80)
                    
                    Circle()
                        .trim(from: 0, to: viewModel.timeRemaining / viewModel.timeLimit)
                        .stroke(Color.ncNeuralSpark, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .frame(width: 80, height: 80)
                        .rotationEffect(.degrees(-90))
                        .animation(.linear(duration: 0.1), value: viewModel.timeRemaining)
                    
                    Text(String(format: "%.1f", viewModel.timeRemaining))
                        .font(.headline)
                        .foregroundColor(.ncNeuralSpark)
                }
                
                Spacer()
                
                // Score
                VStack {
                    Text("Score")
                        .font(.caption)
                        .foregroundColor(.ncNeuralText)
                    Text("\(viewModel.score)")
                        .font(.title2)
                        .foregroundColor(.ncNeuralSpark)
                        .fontWeight(.bold)
                }
            }
            .padding()
            
            Spacer()
            
            // Question or Task-specific UI
            if let task = viewModel.currentTask {
                if let stroopTask = task as? StroopTask {
                    StroopTaskView(task: stroopTask)
                } else if let memoryTask = task as? MemoryMatrixTask {
                    MemoryTaskView(task: memoryTask, viewModel: viewModel)
                } else {
                    Text(task.question)
                        .font(.system(size: 36, weight: .semibold, design: .rounded))
                        .foregroundColor(.ncNeuralText)
                        .multilineTextAlignment(.center)
                        .padding()
                }
            }
            
            // Answer options (only show after delay, and only for tasks with options)
            // Use stored currentOptions instead of task.options to prevent changes
            if viewModel.showingOptions, !viewModel.currentOptions.isEmpty, let task = viewModel.currentTask, !(task is MemoryMatrixTask) {
                VStack(spacing: 12) {
                    ForEach(Array(viewModel.currentOptions.enumerated()), id: \.offset) { index, option in
                        Button {
                            viewModel.submitAnswer(option)
                        } label: {
                            Text(option)
                                .font(.title3)
                                .foregroundColor(viewModel.showingResult && option == viewModel.correctAnswer ? .ncNeuralSpark : .white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(
                                    viewModel.showingResult && option == viewModel.correctAnswer ? Color.ncNeuralSpark.opacity(0.3) : Color.ncNeuralPath
                                )
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(
                                            viewModel.showingResult && option == viewModel.correctAnswer ? Color.ncNeuralSpark : Color.clear,
                                            lineWidth: 2
                                        )
                                )
                        }
                        .disabled(viewModel.showingResult)
                    }
                }
                .padding(.horizontal, 40)
                .transition(.opacity.combined(with: .scale(scale: 0.95)))
            } else if viewModel.currentTask != nil && !(viewModel.currentTask is MemoryMatrixTask) && !viewModel.showingOptions {
                // Show loading indicator while options are being prepared
                Text("Preparing...")
                    .font(.caption)
                    .foregroundColor(.ncNeuralText)
                    .padding()
            }
            
            // Result feedback
            if viewModel.showingResult {
                Text(viewModel.isCorrect ? "Correct!" : "Incorrect")
                    .font(.title2)
                    .foregroundColor(viewModel.isCorrect ? .ncNeuralSpark : .red)
                    .padding()
            }
            
            Spacer()
        }
    }
}

// MARK: - Standalone Game ViewModel
class StandaloneGameViewModel: ObservableObject {
    @Published var isPlaying = false
    @Published var score = 0
    @Published var currentTask: (any CognitiveTask)?
    @Published var currentOptions: [String] = [] // Store options separately to prevent changes
    @Published var correctAnswer: String = "" // Store correct answer separately
    @Published var showingResult = false
    @Published var isCorrect = false
    @Published var timeRemaining: TimeInterval = 0
    @Published var timeLimit: TimeInterval = 30.0
    @Published var showingOptions = false // Control when to show answer options
    
    private var timer: Timer?
    private var fatigueIndex: Double = 0.0
    private var gameType: CognitiveTaskType = .arithmetic
    private var difficulty: Difficulty = .medium
    private var engine: CognitiveEngine?
    
    func startGame(gameType: CognitiveTaskType, difficulty: Difficulty) {
        // Stop any existing timers
        timer?.invalidate()
        timer = nil
        
        self.gameType = gameType
        self.difficulty = difficulty
        self.engine = CognitiveEngineFactory.engine(for: gameType)
        self.score = 0
        self.fatigueIndex = 0.0
        self.isPlaying = true
        
        // Generate first task on main thread
        DispatchQueue.main.async { [weak self] in
            self?.generateNextTask()
        }
    }
    
    private func generateNextTask() {
        guard let engine = engine else { return }
        
        // Stop any existing timer
        timer?.invalidate()
        timer = nil
        
        // Hide options first to prevent rapid changes
        showingOptions = false
        showingResult = false
        isCorrect = false
        currentOptions = [] // Clear previous options
        correctAnswer = "" // Clear previous answer
        
        // Generate new task
        let newTask = engine.generateTask(difficulty: difficulty, fatigueIndex: fatigueIndex)
        currentTask = newTask
        currentOptions = newTask.options ?? [] // Store options immediately and keep them stable
        correctAnswer = newTask.correctAnswer // Store correct answer separately
        timeLimit = engine.getTimeLimit(difficulty: difficulty, fatigueIndex: fatigueIndex)
        timeRemaining = timeLimit
        
        // Show options after a short delay to let user see the question
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { [weak self] in
            guard let self = self, self.isPlaying else { return }
            self.showingOptions = true
            
            // Start timer only after options are shown
            self.timer?.invalidate()
            self.timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] timer in
                guard let self = self, self.isPlaying else {
                    timer.invalidate()
                    return
                }
                self.timeRemaining -= 0.1
                
                if self.timeRemaining <= 0 {
                    timer.invalidate()
                    self.handleTimeout()
                }
            }
        }
    }
    
    func submitAnswer(_ answer: String) {
        guard !showingResult, !correctAnswer.isEmpty else { return }
        
        // Stop timer immediately
        timer?.invalidate()
        timer = nil
        
        // Update state on main thread
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.isCorrect = answer == self.correctAnswer
            self.showingResult = true
            
            if self.isCorrect {
                self.score += 10
                self.fatigueIndex += 0.05 // Increase fatigue more slowly in standalone mode
            } else {
                self.fatigueIndex += 0.15
            }
            
            // Move to next task after delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) { [weak self] in
                self?.generateNextTask()
            }
        }
    }
    
    private func handleTimeout() {
        // Stop timer
        timer?.invalidate()
        timer = nil
        
        // Update state on main thread
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.showingResult = true
            self.isCorrect = false
            self.fatigueIndex += 0.2
            
            // Move to next task after delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) { [weak self] in
                self?.generateNextTask()
            }
        }
    }
    
    func stopGame() {
        timer?.invalidate()
        isPlaying = false
    }
    
    deinit {
        timer?.invalidate()
    }
}
