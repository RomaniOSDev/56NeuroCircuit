//
//  TrainingHistoryView.swift
//  56NeuroCircuit
//
//  Created by Роман Главацкий on 17.01.2026.
//

import SwiftUI
import Combine

struct TrainingHistoryView: View {
    @StateObject private var storage = ProgressStorage()
    @State private var selectedSession: CircuitSession?
    @State private var filterDate: DateFilter = .all
    @State private var sortBy: SortOption = .date
    
    enum DateFilter: String, CaseIterable {
        case all = "All"
        case today = "Today"
        case week = "This Week"
        case month = "This Month"
    }
    
    enum SortOption: String, CaseIterable {
        case date = "Date"
        case nsi = "NSI"
        case duration = "Duration"
    }
    
    private var filteredSessions: [CircuitSession] {
        var sessions = storage.loadProgress().sessions
        
        // Filter by date
        switch filterDate {
        case .all:
            break
        case .today:
            let today = Calendar.current.startOfDay(for: Date())
            sessions = sessions.filter { $0.date >= today }
        case .week:
            let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
            sessions = sessions.filter { $0.date >= weekAgo }
        case .month:
            let monthAgo = Calendar.current.date(byAdding: .month, value: -1, to: Date()) ?? Date()
            sessions = sessions.filter { $0.date >= monthAgo }
        }
        
        // Sort
        switch sortBy {
        case .date:
            sessions.sort { $0.date > $1.date }
        case .nsi:
            sessions.sort { $0.metrics.neuroStaminaIndex > $1.metrics.neuroStaminaIndex }
        case .duration:
            sessions.sort { $0.totalDuration > $1.totalDuration }
        }
        
        return sessions
    }
    
    var body: some View {
        ZStack {
            Color.ncNeuralDark.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Filters
                HStack {
                    Picker("Filter", selection: $filterDate) {
                        ForEach(DateFilter.allCases, id: \.self) { filter in
                            Text(filter.rawValue).tag(filter)
                        }
                    }
                    .pickerStyle(.segmented)
                    
                    Picker("Sort", selection: $sortBy) {
                        ForEach(SortOption.allCases, id: \.self) { option in
                            Text(option.rawValue).tag(option)
                        }
                    }
                    .pickerStyle(.menu)
                    .foregroundColor(.white)
                }
                .padding()
                
                // Statistics Summary
                if !filteredSessions.isEmpty {
                    StatisticsSummary(sessions: filteredSessions)
                        .padding()
                }
                
                // Sessions List
                if filteredSessions.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "clock.arrow.circlepath")
                            .font(.system(size: 60))
                            .foregroundColor(.ncNeuralPath)
                        
                        Text("No Training Sessions")
                            .font(.title2)
                            .foregroundColor(.ncNeuralText)
                        
                        Text("Complete a circuit to see your history here")
                            .font(.caption)
                            .foregroundColor(.ncNeuralPath)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(filteredSessions) { session in
                                SessionCard(session: session) {
                                    selectedSession = session
                                }
                            }
                        }
                        .padding()
                    }
                }
            }
        }
        .navigationTitle("Training History")
        .navigationBarTitleDisplayMode(.large)
        .sheet(item: $selectedSession) { session in
            SessionDetailView(session: session)
        }
    }
}

// MARK: - Statistics Summary
struct StatisticsSummary: View {
    let sessions: [CircuitSession]
    
    private var averageNSI: Double {
        guard !sessions.isEmpty else { return 0 }
        return sessions.map { $0.metrics.neuroStaminaIndex }.reduce(0, +) / Double(sessions.count)
    }
    
    private var totalMinutes: Double {
        sessions.reduce(0) { $0 + ($1.totalDuration / 60.0) }
    }
    
    private var totalRounds: Int {
        sessions.reduce(0) { $0 + $1.roundsCompleted }
    }
    
    var body: some View {
        HStack(spacing: 12) {
            StatCard(title: "Sessions", value: "\(sessions.count)", color: .ncNeuralSpark)
            StatCard(title: "Avg NSI", value: String(format: "%.2f", averageNSI), color: .ncNeuralText)
            StatCard(title: "Total Time", value: String(format: "%.0f min", totalMinutes), color: .ncNeuralText)
            StatCard(title: "Rounds", value: "\(totalRounds)", color: .ncNeuralText)
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.caption2)
                .foregroundColor(.ncNeuralPath)
            
            Text(value)
                .font(.headline)
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color.ncNeuralPath.opacity(0.3))
        .cornerRadius(12)
    }
}

// MARK: - Session Card
struct SessionCard: View {
    let session: CircuitSession
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(session.circuitName)
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        Text(session.date, style: .date)
                            .font(.caption)
                            .foregroundColor(.ncNeuralText)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("NSI")
                            .font(.caption2)
                            .foregroundColor(.ncNeuralPath)
                        Text(String(format: "%.2f", session.metrics.neuroStaminaIndex))
                            .font(.title3)
                            .foregroundColor(.ncNeuralSpark)
                            .fontWeight(.bold)
                    }
                }
                
                HStack {
                    Label("\(session.roundsCompleted) rounds", systemImage: "repeat")
                        .font(.caption)
                        .foregroundColor(.ncNeuralText)
                    
                    Spacer()
                    
                    Label(String(format: "%.0f min", session.totalDuration / 60), systemImage: "clock")
                        .font(.caption)
                        .foregroundColor(.ncNeuralText)
                }
            }
            .padding()
            .background(Color.ncNeuralPath.opacity(0.3))
            .cornerRadius(12)
        }
    }
}

// MARK: - Session Detail View
struct SessionDetailView: View {
    let session: CircuitSession
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.ncNeuralDark.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Header Info
                        VStack(spacing: 12) {
                            Text(session.circuitName)
                                .font(.title2)
                                .foregroundColor(.ncNeuralSpark)
                            
                            Text(session.date, style: .date)
                                .font(.subheadline)
                                .foregroundColor(.ncNeuralText)
                            
                            Text(session.date, style: .time)
                                .font(.caption)
                                .foregroundColor(.ncNeuralPath)
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.ncNeuralPath.opacity(0.3))
                        .cornerRadius(16)
                        
                        // Metrics
                        DualInsightsView(metrics: session.metrics, results: session.results)
                    }
                    .padding()
                }
            }
            .navigationTitle("Session Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(.ncNeuralSpark)
                }
            }
        }
    }
}

extension CircuitSession: Identifiable {}
