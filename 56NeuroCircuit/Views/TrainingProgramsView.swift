//
//  TrainingProgramsView.swift
//  56NeuroCircuit
//
//  Created by Роман Главацкий on 17.01.2026.
//

import SwiftUI

struct TrainingProgramsView: View {
    @StateObject private var profileManager = ProfileManager()
    @State private var selectedProgram: TrainingProgram?
    @State private var activeProgram: ActiveProgram?
    @State private var circuitToStart: NeuroCircuit?
    
    var body: some View {
        ZStack {
            Color.ncNeuralDark.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 20) {
                    // Active Program (if any)
                    if let active = activeProgram {
                        ActiveProgramCard(program: active) {
                            // Start today's session
                            startProgramSession(active)
                        }
                    }
                    
                    // Available Programs
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Available Programs")
                            .font(.title2)
                            .foregroundColor(.ncNeuralSpark)
                            .padding(.horizontal)
                        
                        ForEach(TrainingProgram.programs) { program in
                            ProgramCard(program: program) {
                                selectedProgram = program
                            }
                        }
                    }
                    .padding(.bottom)
                }
                .padding()
            }
        }
        .navigationTitle("Training Programs")
        .navigationBarTitleDisplayMode(.large)
        .sheet(item: $selectedProgram) { program in
            ProgramDetailView(program: program) {
                startProgram(program)
            }
        }
        .sheet(item: $circuitToStart) { circuit in
            ActiveCircuitView(circuit: circuit)
        }
        .onAppear {
            loadActiveProgram()
        }
    }
    
    private func startProgram(_ program: TrainingProgram) {
        let active = ActiveProgram(
            programId: program.id,
            programName: program.name,
            startDate: Date(),
            currentDay: 1,
            totalDays: program.duration
        )
        saveActiveProgram(active)
        activeProgram = active
        selectedProgram = nil
    }
    
    private func startProgramSession(_ active: ActiveProgram) {
        // Build circuit from program for today
        if let circuit = buildCircuitFromProgram(active) {
            circuitToStart = circuit
        }
    }
    
    private func buildCircuitFromProgram(_ active: ActiveProgram) -> NeuroCircuit? {
        guard let program = TrainingProgram.programs.first(where: { $0.id == active.programId }) else {
            return nil
        }
        
        let rounds = program.rounds.map { round in
            let physicalBlock = PhysicalBlock(
                activity: round.physicalActivity,
                duration: round.physicalDuration,
                intensity: round.physicalIntensity
            )
            let cognitiveBlock = CognitiveBlock(
                type: round.cognitiveType,
                difficulty: round.cognitiveDifficulty,
                timeLimit: round.cognitiveDifficulty == .easy ? 30.0 : round.cognitiveDifficulty == .medium ? 20.0 : 15.0
            )
            return CircuitRound(physicalBlock: physicalBlock, cognitiveBlock: cognitiveBlock, restDuration: round.restDuration)
        }
        
        return NeuroCircuit(name: active.programName, rounds: rounds)
    }
    
    private func loadActiveProgram() {
        if let data = UserDefaults.standard.data(forKey: "active_program"),
           let active = try? JSONDecoder().decode(ActiveProgram.self, from: data) {
            // Check if program is still active (not expired)
            let daysSinceStart = Calendar.current.dateComponents([.day], from: active.startDate, to: Date()).day ?? 0
            if daysSinceStart < active.totalDays {
                activeProgram = active
            } else {
                // Program completed
                UserDefaults.standard.removeObject(forKey: "active_program")
            }
        }
    }
    
    private func saveActiveProgram(_ active: ActiveProgram) {
        if let encoded = try? JSONEncoder().encode(active) {
            UserDefaults.standard.set(encoded, forKey: "active_program")
        }
    }
}

struct ActiveProgramCard: View {
    let program: ActiveProgram
    let onStart: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Active Program")
                    .font(.headline)
                    .foregroundColor(.ncNeuralSpark)
                
                Spacer()
                
                Text("Day \(program.currentDay)/\(program.totalDays)")
                    .font(.subheadline)
                    .foregroundColor(.ncNeuralText)
            }
            
            Text(program.programName)
                .font(.title3)
                .foregroundColor(.white)
                .fontWeight(.semibold)
            
            ProgressView(value: Double(program.currentDay), total: Double(program.totalDays))
                .tint(.ncNeuralSpark)
            
            Button(action: onStart) {
                Text("Start Today's Session")
                    .font(.headline)
                    .foregroundColor(.ncNeuralDark)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.ncNeuralSpark)
                    .cornerRadius(12)
            }
        }
        .padding()
        .background(Color.ncNeuralPath.opacity(0.3))
        .cornerRadius(16)
    }
}

struct ProgramCard: View {
    let program: TrainingProgram
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                Image(systemName: program.icon)
                    .font(.title)
                    .foregroundColor(.ncNeuralSpark)
                    .frame(width: 50)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text(program.name)
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Text(program.description)
                        .font(.caption)
                        .foregroundColor(.ncNeuralText)
                        .lineLimit(2)
                    
                    HStack {
                        Label("\(program.duration) days", systemImage: "calendar")
                            .font(.caption2)
                            .foregroundColor(.ncNeuralPath)
                        
                        Spacer()
                        
                        Text(program.difficulty.rawValue)
                            .font(.caption2)
                            .foregroundColor(.ncNeuralPath)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.ncNeuralPath.opacity(0.3))
                            .cornerRadius(8)
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.ncNeuralPath)
            }
            .padding()
            .background(Color.ncNeuralPath.opacity(0.3))
            .cornerRadius(12)
        }
    }
}

struct ProgramDetailView: View {
    let program: TrainingProgram
    let onStart: () -> Void
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.ncNeuralDark.ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        // Header
                        VStack(alignment: .leading, spacing: 12) {
                            Text(program.name)
                                .font(.title)
                                .foregroundColor(.ncNeuralSpark)
                            
                            Text(program.description)
                                .font(.subheadline)
                                .foregroundColor(.ncNeuralText)
                            
                            HStack {
                                Label("\(program.duration) days", systemImage: "calendar")
                                Label(program.difficulty.rawValue, systemImage: "chart.bar.fill")
                            }
                            .font(.caption)
                            .foregroundColor(.ncNeuralPath)
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.ncNeuralPath.opacity(0.3))
                        .cornerRadius(16)
                        
                        // Rounds
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Circuit Structure")
                                .font(.headline)
                                .foregroundColor(.ncNeuralSpark)
                            
                            ForEach(Array(program.rounds.enumerated()), id: \.offset) { index, round in
                                RoundPreviewCard(round: round, index: index)
                            }
                        }
                        .padding()
                        .background(Color.ncNeuralPath.opacity(0.3))
                        .cornerRadius(16)
                        
                        Button(action: {
                            onStart()
                            dismiss()
                        }) {
                            Text("Start Program")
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
            }
            .navigationTitle("Program Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") {
                        dismiss()
                    }
                    .foregroundColor(.ncNeuralSpark)
                }
            }
        }
    }
}

struct RoundPreviewCard: View {
    let round: TrainingProgram.ProgramRound
    let index: Int
    
    var body: some View {
        HStack {
            Text("\(index + 1)")
                .font(.headline)
                .foregroundColor(.ncNeuralSpark)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(round.physicalActivity.rawValue)
                    .font(.subheadline)
                    .foregroundColor(.white)
                
                Text("\(Int(round.physicalDuration))s • \(round.cognitiveType.rawValue) • \(round.cognitiveDifficulty.rawValue)")
                    .font(.caption)
                    .foregroundColor(.ncNeuralText)
            }
            
            Spacer()
        }
        .padding()
        .background(Color.ncNeuralDark.opacity(0.5))
        .cornerRadius(8)
    }
}

struct ActiveProgram: Identifiable, Codable {
    let id = UUID()
    let programId: UUID
    let programName: String
    let startDate: Date
    var currentDay: Int
    let totalDays: Int
}