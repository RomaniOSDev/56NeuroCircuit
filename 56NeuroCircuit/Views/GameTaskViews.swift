//
//  GameTaskViews.swift
//  56NeuroCircuit
//
//  Created by Роман Главацкий on 17.01.2026.
//

import SwiftUI

// MARK: - Stroop Task View
struct StroopTaskView: View {
    let task: StroopTask
    
    private var colorForName: Color {
        switch task.wordColor {
        case .red:
            return .red
        case .blue:
            return .blue
        case .green:
            return .green
        case .yellow:
            return .yellow
        case .purple:
            return .purple
        case .orange:
            return .orange
        }
    }
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Name the COLOR of the word")
                .font(.headline)
                .foregroundColor(.ncNeuralText)
                .multilineTextAlignment(.center)
            
            Text(task.word)
                .font(.system(size: 48, weight: .bold, design: .rounded))
                .foregroundColor(colorForName)
                .padding()
        }
    }
}

// MARK: - Memory Matrix Task View
struct MemoryTaskView: View {
    let task: MemoryMatrixTask
    @ObservedObject var viewModel: StandaloneGameViewModel
    @State private var selectedCells: [Int] = []
    @State private var showSequence = true
    @State private var currentTaskId: UUID?
    
    var body: some View {
        VStack(spacing: 20) {
            if showSequence {
                Text("Memorize the highlighted cells")
                    .font(.headline)
                    .foregroundColor(.ncNeuralText)
                
                // Grid
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: task.gridSize), spacing: 8) {
                    ForEach(0..<(task.gridSize * task.gridSize), id: \.self) { index in
                        Rectangle()
                            .fill(task.highlightedPositions.contains(index) ? Color.ncNeuralSpark : Color.ncNeuralPath)
                            .frame(width: 50, height: 50)
                            .cornerRadius(8)
                    }
                }
                .padding()
                
                // Auto-hide after 3 seconds
                .onAppear {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                        showSequence = false
                    }
                }
            } else {
                Text("Tap the cells in the correct order")
                    .font(.headline)
                    .foregroundColor(.ncNeuralText)
                
                // Interactive grid
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: task.gridSize), spacing: 8) {
                    ForEach(0..<(task.gridSize * task.gridSize), id: \.self) { index in
                        Button(action: {
                            if !selectedCells.contains(index) {
                                selectedCells.append(index)
                                
                                // Check if sequence is complete
                                if selectedCells.count == task.correctSequence.count {
                                    let answer = selectedCells.map { String($0) }.joined(separator: ",")
                                    viewModel.submitAnswer(answer)
                                }
                            }
                        }) {
                            Rectangle()
                                .fill(selectedCells.contains(index) ? Color.ncNeuralSpark : Color.ncNeuralPath)
                                .frame(width: 50, height: 50)
                                .cornerRadius(8)
                                .overlay(
                                    selectedCells.contains(index) ?
                                    Text("\(selectedCells.firstIndex(of: index)! + 1)")
                                        .foregroundColor(.ncNeuralDark)
                                        .fontWeight(.bold) : nil
                                )
                        }
                        .disabled(viewModel.showingResult)
                    }
                }
                .padding()
            }
        }
        .onChange(of: viewModel.currentTask?.id) { newId in
            // Reset when new task appears
            if let newId = newId, newId != currentTaskId {
                currentTaskId = newId
                selectedCells = []
                showSequence = true
            }
        }
        .onAppear {
            currentTaskId = viewModel.currentTask?.id
        }
    }
}