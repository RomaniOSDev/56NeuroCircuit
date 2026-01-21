//
//  CircuitBuilderView.swift
//  56NeuroCircuit
//
//  Created by Роман Главацкий on 17.01.2026.
//

import SwiftUI

struct CircuitBuilderView: View {
    @StateObject private var viewModel = CircuitBuilderViewModel()
    @State private var circuitName = "My Circuit"
    @State private var builtCircuit: NeuroCircuit?
    
    var body: some View {
        ZStack {
            Color.ncNeuralDark.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 0) {
                    // Main content: Physical and Cognitive sections
                    HStack(alignment: .top, spacing: 0) {
                        // Physical Section (Left)
                        VStack(alignment: .leading, spacing: 20) {
                            Text("Physical")
                                .font(.title2)
                                .foregroundColor(.ncNeuralSpark)
                                .padding(.bottom, 10)
                            
                            // Activity Selection
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Activity")
                                    .foregroundColor(.ncNeuralText)
                                    .font(.headline)
                                
                                Picker("Activity", selection: $viewModel.selectedPhysicalActivity) {
                                    ForEach(PhysicalActivity.allCases) { activity in
                                        Text(activity.rawValue).tag(activity)
                                    }
                                }
                                .pickerStyle(.menu)
                                .foregroundColor(.white)
                            }
                            
                            // Duration
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Duration: \(Int(viewModel.physicalDuration))s")
                                    .foregroundColor(.ncNeuralText)
                                    .font(.headline)
                                
                                Slider(value: $viewModel.physicalDuration, in: 15...180, step: 15)
                                    .tint(.ncNeuralSpark)
                            }
                            
                            // Intensity (for non-free modes) or RPE/Heart Rate (for free mode)
                            if viewModel.isFreeMode {
                                // RPE
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("RPE (1-10)")
                                        .foregroundColor(.ncNeuralText)
                                        .font(.headline)
                                    
                                    HStack {
                                        Text("1")
                                            .font(.caption)
                                            .foregroundColor(.ncNeuralText)
                                        
                                        Slider(value: Binding(
                                            get: { Double(viewModel.rpeValue) },
                                            set: { viewModel.rpeValue = Int($0) }
                                        ), in: 1...10, step: 1)
                                        .tint(.ncNeuralSpark)
                                        
                                        Text("10")
                                            .font(.caption)
                                            .foregroundColor(.ncNeuralText)
                                    }
                                    
                                    Text("Current: \(viewModel.rpeValue)")
                                        .font(.caption2)
                                        .foregroundColor(.ncNeuralSpark)
                                }
                                
                                // Heart Rate (optional)
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Heart Rate (BPM, optional)")
                                        .foregroundColor(.ncNeuralText)
                                        .font(.headline)
                                    
                                    TextField("Enter heart rate", text: $viewModel.heartRateValue)
                                        .keyboardType(.numberPad)
                                        .foregroundColor(.white)
                                        .padding()
                                        .background(Color.ncNeuralPath.opacity(0.3))
                                        .cornerRadius(8)
                                }
                            } else {
                                // Intensity for other activities
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Intensity")
                                        .foregroundColor(.ncNeuralText)
                                        .font(.headline)
                                    
                                    Picker("Intensity", selection: $viewModel.physicalIntensity) {
                                        ForEach(PhysicalBlock.Intensity.allCases, id: \.self) { intensity in
                                            Text(intensity.rawValue).tag(intensity)
                                        }
                                    }
                                    .pickerStyle(.segmented)
                                }
                            }
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.ncNeuralPath.opacity(0.3))
                        
                        Divider()
                            .background(Color.ncNeuralPath)
                        
                        // Cognitive Section (Right)
                        VStack(alignment: .leading, spacing: 20) {
                            Text("Cognitive")
                                .font(.title2)
                                .foregroundColor(.ncNeuralSpark)
                                .padding(.bottom, 10)
                            
                            // Task Type
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Task Type")
                                    .foregroundColor(.ncNeuralText)
                                    .font(.headline)
                                
                                Picker("Task Type", selection: $viewModel.selectedCognitiveType) {
                                    ForEach(CognitiveTaskType.allCases) { type in
                                        Text(type.rawValue).tag(type)
                                    }
                                }
                                .pickerStyle(.menu)
                                .foregroundColor(.white)
                            }
                            
                            // Difficulty
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Difficulty")
                                    .foregroundColor(.ncNeuralText)
                                    .font(.headline)
                                
                                Picker("Difficulty", selection: $viewModel.cognitiveDifficulty) {
                                    ForEach(Difficulty.allCases, id: \.self) { difficulty in
                                        Text(difficulty.rawValue).tag(difficulty)
                                    }
                                }
                                .pickerStyle(.segmented)
                            }
                            
                            // Add Round Button
                            Button(action: {
                                viewModel.addRound()
                            }) {
                                Text("Add Round")
                                    .font(.headline)
                                    .foregroundColor(.ncNeuralDark)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.ncNeuralSpark)
                                    .cornerRadius(12)
                            }
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.ncNeuralPath.opacity(0.3))
                    }
                    .frame(minHeight: 400) // Minimum height for the two-column layout
                    
                    // Rounds List (Bottom)
                    if !viewModel.rounds.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Rounds: \(viewModel.rounds.count)")
                                .font(.headline)
                                .foregroundColor(.ncNeuralSpark)
                            
                            ScrollView(.horizontal, showsIndicators: true) {
                                LazyHStack(spacing: 12) {
                                    ForEach(Array(viewModel.rounds.enumerated()), id: \.element.id) { index, round in
                                        RoundCard(round: round, index: index) {
                                            viewModel.removeRound(at: index)
                                        }
                                    }
                                }
                                .padding(.horizontal, 16)
                            }
                            .frame(height: 200) // Fixed height to ensure visibility
                            .scrollIndicators(.visible) // Make scroll indicators visible
                            
                            HStack {
                                Button(action: {
                                    builtCircuit = viewModel.buildCircuit(name: circuitName)
                                }) {
                                    Text("Start Circuit")
                                        .font(.headline)
                                        .foregroundColor(.ncNeuralDark)
                                        .frame(maxWidth: .infinity)
                                        .padding()
                                        .background(Color.ncNeuralSpark)
                                        .cornerRadius(12)
                                }
                                
                                Button(action: {
                                    viewModel.clearAll()
                                }) {
                                    Text("Clear All")
                                        .font(.headline)
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity)
                                        .padding()
                                        .background(Color.ncNeuralPath)
                                        .cornerRadius(12)
                                }
                            }
                        }
                        .padding()
                        .background(Color.ncNeuralDark.opacity(0.9))
                        .cornerRadius(16)
                        .padding()
                    }
                }
            }
        }
        .navigationTitle("Circuit Builder")
        .sheet(item: $builtCircuit) { circuit in
            ActiveCircuitView(circuit: circuit)
        }
    }
}

struct RoundCard: View {
    let round: CircuitRound
    let index: Int
    let onDelete: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Round \(index + 1)")
                    .font(.headline)
                    .foregroundColor(.ncNeuralSpark)
                Spacer()
                Button(action: onDelete) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.ncNeuralText)
                }
            }
            
            Text(round.physicalBlock.activity.rawValue)
                .font(.caption)
                .foregroundColor(.white)
            
            Text("\(Int(round.physicalBlock.duration))s")
                .font(.caption2)
                .foregroundColor(.ncNeuralText)
            
            if round.physicalBlock.activity == .free {
                if let rpe = round.physicalBlock.rpe {
                    Text("RPE: \(rpe)/10")
                        .font(.caption2)
                        .foregroundColor(.ncNeuralSpark)
                }
                if let hr = round.physicalBlock.heartRate {
                    Text("HR: \(hr) BPM")
                        .font(.caption2)
                        .foregroundColor(.ncNeuralSpark)
                }
            } else if let intensity = round.physicalBlock.intensity {
                Text(intensity.rawValue)
                    .font(.caption2)
                    .foregroundColor(.ncNeuralText)
            }
            
            Text(round.cognitiveBlock.type.rawValue)
                .font(.caption)
                .foregroundColor(.white)
            
            Text(round.cognitiveBlock.difficulty.rawValue)
                .font(.caption2)
                .foregroundColor(.ncNeuralText)
        }
        .padding()
        .frame(width: 150)
        .background(Color.ncNeuralPath)
        .cornerRadius(12)
    }
}