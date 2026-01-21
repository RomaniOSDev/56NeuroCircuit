//
//  ActiveCircuitView.swift
//  56NeuroCircuit
//
//  Created by Роман Главацкий on 17.01.2026.
//

import SwiftUI

struct ActiveCircuitView: View {
    @StateObject private var viewModel: ActiveCircuitViewModel
    @Environment(\.dismiss) var dismiss
    @State private var showingResults = false
    
    init(circuit: NeuroCircuit) {
        _viewModel = StateObject(wrappedValue: ActiveCircuitViewModel(circuit: circuit))
    }
    
    var body: some View {
        ZStack {
            Color.ncNeuralDark.ignoresSafeArea()
            
            switch viewModel.currentPhase {
            case .physical:
                PhysicalPhaseView(viewModel: viewModel)
            case .cognitive:
                CognitivePhaseView(viewModel: viewModel)
            case .rest:
                RestPhaseView(viewModel: viewModel)
            case .completed:
                CompletedPhaseView(viewModel: viewModel) {
                    showingResults = true
                }
            }
            
            // Progress indicator
            VStack {
                HStack {
                    Text("Round \(viewModel.currentRoundIndex + 1)/\(viewModel.circuit.rounds.count)")
                        .foregroundColor(.ncNeuralText)
                        .font(.caption)
                    
                    Spacer()
                    
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.ncNeuralText)
                            .font(.title2)
                    }
                }
                .padding()
                
                ProgressView(value: viewModel.progress)
                    .tint(.ncNeuralSpark)
                    .padding(.horizontal)
                
                Spacer()
            }
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showingResults) {
            DualInsightsView(metrics: viewModel.metrics, results: viewModel.roundResults)
        }
        .sheet(isPresented: $viewModel.showingInputDialog) {
            FreeModeInputView(viewModel: viewModel)
        }
    }
}

// MARK: - Physical Phase
struct PhysicalPhaseView: View {
    @ObservedObject var viewModel: ActiveCircuitViewModel
    
    var body: some View {
        ZStack {
            Color.ncNeuralDark.ignoresSafeArea()
            
            // Pulsing background elements
            Circle()
                .fill(Color.ncNeuralPath.opacity(0.3))
                .frame(width: 300, height: 300)
                .scaleEffect(1.2)
                .blur(radius: 50)
                .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: UUID())
            
            VStack(spacing: 40) {
                Spacer()
                
                // Large countdown timer
                Text(timeString(from: viewModel.physicalTimeRemaining))
                    .font(.system(size: 72, weight: .bold, design: .rounded))
                    .foregroundColor(.ncNeuralSpark)
                
                // Activity name
                if let round = viewModel.currentRound {
                    Text(round.physicalBlock.activity.rawValue)
                        .font(.title2)
                        .foregroundColor(.white)
                }
                
                // Effort indicator (RPE / Heart Rate)
                VStack(spacing: 12) {
                    if viewModel.isFreeMode {
                        // For free mode, show RPE/Heart Rate values
                        if let rpe = viewModel.currentRPE {
                            Text("RPE: \(rpe)/10")
                                .font(.headline)
                                .foregroundColor(.ncNeuralSpark)
                        }
                        if !viewModel.currentHeartRate.isEmpty, let hr = Int(viewModel.currentHeartRate) {
                            Text("Heart Rate: \(hr) BPM")
                                .font(.headline)
                                .foregroundColor(.ncNeuralSpark)
                        }
                        if viewModel.currentRPE == nil && viewModel.currentHeartRate.isEmpty {
                            Text("Tap to input RPE/Heart Rate")
                                .font(.caption)
                                .foregroundColor(.ncNeuralText)
                                .padding()
                                .background(Color.ncNeuralPath.opacity(0.3))
                                .cornerRadius(8)
                                .onTapGesture {
                                    viewModel.showingInputDialog = true
                                }
                        }
                    } else {
                        // For other activities, show effort bar
                        Text("Target Effort")
                            .font(.headline)
                            .foregroundColor(.ncNeuralText)
                        
                        GeometryReader { geometry in
                            ZStack(alignment: .leading) {
                                Rectangle()
                                    .fill(Color.ncNeuralPath)
                                    .frame(height: 20)
                                    .cornerRadius(10)
                                
                                Rectangle()
                                    .fill(Color.ncNeuralSpark)
                                    .frame(width: geometry.size.width * viewModel.targetHeartRate, height: 20)
                                    .cornerRadius(10)
                                    .animation(.linear(duration: 0.3), value: viewModel.targetHeartRate)
                            }
                        }
                        .frame(height: 20)
                        .padding(.horizontal, 40)
                    }
                }
                
                // Next cognitive task preview
                if let round = viewModel.currentRound {
                    HStack {
                        Image(systemName: "brain.head.profile")
                            .foregroundColor(.ncNeuralText)
                        Text("Next: \(round.cognitiveBlock.type.rawValue)")
                            .font(.caption)
                            .foregroundColor(.ncNeuralText)
                    }
                    .padding()
                    .background(Color.ncNeuralPath.opacity(0.3))
                    .cornerRadius(8)
                }
                
                Spacer()
            }
        }
    }
    
    private func timeString(from timeInterval: TimeInterval) -> String {
        let minutes = Int(timeInterval) / 60
        let seconds = Int(timeInterval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

// MARK: - Cognitive Phase
struct CognitivePhaseView: View {
    @ObservedObject var viewModel: ActiveCircuitViewModel
    
    var body: some View {
        ZStack {
            Color.ncNeuralDark.ignoresSafeArea()
            
            VStack(spacing: 30) {
                Spacer()
                
                // Timer ring
                ZStack {
                    Circle()
                        .stroke(Color.ncNeuralPath, lineWidth: 4)
                        .frame(width: 120, height: 120)
                    
                    Circle()
                        .trim(from: 0, to: viewModel.cognitiveTimeRemaining / (viewModel.currentRound?.cognitiveBlock.timeLimit ?? 1))
                        .stroke(Color.ncNeuralSpark, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .frame(width: 120, height: 120)
                        .rotationEffect(.degrees(-90))
                        .animation(.linear(duration: 0.1), value: viewModel.cognitiveTimeRemaining)
                    
                    Text(String(format: "%.1f", viewModel.cognitiveTimeRemaining))
                        .font(.title2)
                        .foregroundColor(.ncNeuralSpark)
                }
                
                // Question
                if let task = viewModel.currentTask {
                    Text(task.question)
                        .font(.system(size: 32, weight: .semibold, design: .rounded))
                        .foregroundColor(.ncNeuralText)
                        .multilineTextAlignment(.center)
                        .padding()
                }
                
                // Answer options
                if !viewModel.currentOptions.isEmpty {
                    VStack(spacing: 12) {
                        ForEach(Array(viewModel.currentOptions.enumerated()), id: \.offset) { index, option in
                            Button(action: {
                                viewModel.submitAnswer(option)
                            }) {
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
}

// MARK: - Rest Phase
struct RestPhaseView: View {
    @ObservedObject var viewModel: ActiveCircuitViewModel
    
    var body: some View {
        ZStack {
            Color.ncNeuralDark.ignoresSafeArea()
            
            VStack(spacing: 30) {
                Spacer()
                
                Text("Rest")
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundColor(.ncNeuralText)
                
                Text(timeString(from: viewModel.restTimeRemaining))
                    .font(.system(size: 36, weight: .semibold, design: .rounded))
                    .foregroundColor(.ncNeuralSpark)
                
                Text("Prepare for next round")
                    .font(.headline)
                    .foregroundColor(.ncNeuralText)
                
                Spacer()
            }
        }
    }
    
    private func timeString(from timeInterval: TimeInterval) -> String {
        let seconds = Int(timeInterval)
        return String(format: "%02d", seconds)
    }
}

// MARK: - Completed Phase
struct CompletedPhaseView: View {
    @ObservedObject var viewModel: ActiveCircuitViewModel
    let onViewResults: () -> Void
    @State private var showingAchievements = false
    
    var body: some View {
        ZStack {
            Color.ncNeuralDark.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 30) {
                    Spacer(minLength: 40)
                    
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.ncNeuralSpark)
                    
                    Text("Circuit Complete!")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(.ncNeuralSpark)
                    
                    VStack(spacing: 12) {
                        Text("Neuro-Stamina Index")
                            .font(.headline)
                            .foregroundColor(.ncNeuralText)
                        
                        Text(String(format: "%.2f", viewModel.metrics.neuroStaminaIndex))
                            .font(.system(size: 48, weight: .bold, design: .rounded))
                            .foregroundColor(.ncNeuralSpark)
                    }
                    .padding()
                    .background(Color.ncNeuralPath.opacity(0.3))
                    .cornerRadius(16)
                    
                    // Show new achievements if any
                    if !viewModel.newAchievements.isEmpty {
                        VStack(spacing: 12) {
                            Text("🏆 New Achievement\(viewModel.newAchievements.count > 1 ? "s" : "")!")
                                .font(.headline)
                                .foregroundColor(.ncNeuralSpark)
                            
                            ForEach(viewModel.newAchievements) { achievement in
                                HStack {
                                    Image(systemName: achievement.icon)
                                        .foregroundColor(.ncNeuralSpark)
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(achievement.title)
                                            .font(.subheadline)
                                            .fontWeight(.semibold)
                                            .foregroundColor(.white)
                                        Text(achievement.description)
                                            .font(.caption)
                                            .foregroundColor(.ncNeuralText)
                                    }
                                    Spacer()
                                }
                                .padding()
                                .background(Color.ncNeuralPath.opacity(0.3))
                                .cornerRadius(12)
                            }
                        }
                        .padding()
                    }
                    
                    Button(action: onViewResults) {
                        Text("View Insights")
                            .font(.headline)
                            .foregroundColor(.ncNeuralDark)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.ncNeuralSpark)
                            .cornerRadius(12)
                    }
                    .padding(.horizontal, 40)
                    
                    Spacer(minLength: 40)
                }
            }
        }
    }
}

// MARK: - Free Mode Input View
struct FreeModeInputView: View {
    @ObservedObject var viewModel: ActiveCircuitViewModel
    @State private var rpeValue: Int = 5
    @State private var heartRateText: String = ""
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.ncNeuralDark.ignoresSafeArea()
                
                VStack(spacing: 30) {
                    Text("Enter Your Effort Level")
                        .font(.title2)
                        .foregroundColor(.ncNeuralSpark)
                        .padding(.top)
                    
                    // RPE Input
                    VStack(spacing: 16) {
                        Text("Rate of Perceived Exertion (RPE)")
                            .font(.headline)
                            .foregroundColor(.ncNeuralText)
                        
                        Text("Scale: 1 (Very Light) - 10 (Maximum)")
                            .font(.caption)
                            .foregroundColor(.ncNeuralText)
                        
                        HStack {
                            Text("1")
                                .font(.caption)
                                .foregroundColor(.ncNeuralText)
                            
                            Slider(value: Binding(
                                get: { Double(rpeValue) },
                                set: { rpeValue = Int($0) }
                            ), in: 1...10, step: 1)
                            .tint(.ncNeuralSpark)
                            
                            Text("10")
                                .font(.caption)
                                .foregroundColor(.ncNeuralText)
                        }
                        
                        Text("RPE: \(rpeValue)/10")
                            .font(.title)
                            .foregroundColor(.ncNeuralSpark)
                            .padding()
                            .background(Color.ncNeuralPath.opacity(0.3))
                            .cornerRadius(12)
                    }
                    .padding()
                    .background(Color.ncNeuralPath.opacity(0.2))
                    .cornerRadius(16)
                    
                    // Heart Rate Input (optional)
                    VStack(spacing: 12) {
                        Text("Heart Rate (BPM, optional)")
                            .font(.headline)
                            .foregroundColor(.ncNeuralText)
                        
                        TextField("Enter heart rate", text: $heartRateText)
                            .keyboardType(.numberPad)
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.ncNeuralPath.opacity(0.3))
                            .cornerRadius(12)
                            .font(.title2)
                    }
                    .padding()
                    .background(Color.ncNeuralPath.opacity(0.2))
                    .cornerRadius(16)
                    
                    Spacer()
                    
                    // Save Button
                    Button(action: {
                        viewModel.saveFreeModeMetrics(
                            rpe: rpeValue,
                            heartRate: heartRateText.isEmpty ? nil : heartRateText
                        )
                        dismiss()
                    }) {
                        Text("Start Exercise")
                            .font(.headline)
                            .foregroundColor(.ncNeuralDark)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.ncNeuralSpark)
                            .cornerRadius(12)
                    }
                    .padding()
                }
                .padding()
            }
            .navigationTitle("Free Mode")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Skip") {
                        viewModel.saveFreeModeMetrics(rpe: nil, heartRate: nil)
                        dismiss()
                    }
                    .foregroundColor(.ncNeuralText)
                }
            }
        }
    }
}