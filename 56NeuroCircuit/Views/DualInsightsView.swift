//
//  DualInsightsView.swift
//  56NeuroCircuit
//
//  Created by Роман Главацкий on 17.01.2026.
//

import SwiftUI
import Charts

struct DualInsightsView: View {
    let metrics: CircuitMetrics
    let results: [RoundResult]
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.ncNeuralDark.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 30) {
                        // Neuro-Stamina Index
                        NSICard(metrics: metrics)
                        
                        // Decompensation Chart
                        DecompensationChart(results: results)
                        
                        // Performance Comparison
                        PerformanceComparison(results: results)
                        
                        // Metrics Summary
                        MetricsSummary(metrics: metrics, results: results)
                    }
                    .padding()
                }
            }
            .navigationTitle("Dual Insights")
            .navigationBarTitleDisplayMode(.large)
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

// MARK: - NSI Card
struct NSICard: View {
    let metrics: CircuitMetrics
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Neuro-Stamina Index")
                .font(.title2)
                .foregroundColor(.ncNeuralSpark)
            
            Text(String(format: "%.2f", metrics.neuroStaminaIndex))
                .font(.system(size: 64, weight: .bold, design: .rounded))
                .foregroundColor(.ncNeuralSpark)
            
            Text(nsiInterpretation(metrics.neuroStaminaIndex))
                .font(.caption)
                .foregroundColor(.ncNeuralText)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.ncNeuralPath.opacity(0.3))
        .cornerRadius(16)
    }
    
    private func nsiInterpretation(_ value: Double) -> String {
        if value >= 3.0 {
            return "Excellent cognitive resilience under fatigue"
        } else if value >= 2.0 {
            return "Good performance maintained throughout"
        } else if value >= 1.0 {
            return "Moderate impact of fatigue on cognition"
        } else {
            return "Significant cognitive decline under fatigue"
        }
    }
}

// MARK: - Decompensation Chart
struct DecompensationChart: View {
    let results: [RoundResult]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Cognitive Performance Over Time")
                .font(.headline)
                .foregroundColor(.ncNeuralSpark)
            
            if #available(iOS 16.0, *) {
                Chart {
                    ForEach(Array(results.enumerated()), id: \.offset) { index, result in
                        if let reactionTime = result.reactionTime {
                            LineMark(
                                x: .value("Round", index + 1),
                                y: .value("Speed", 1.0 / (reactionTime + 0.1))
                            )
                            .foregroundStyle(Color.ncNeuralSpark)
                            .interpolationMethod(.catmullRom)
                            
                            PointMark(
                                x: .value("Round", index + 1),
                                y: .value("Speed", 1.0 / (reactionTime + 0.1))
                            )
                            .foregroundStyle(result.cognitiveCorrect ? Color.ncNeuralSpark : Color.red)
                        }
                    }
                }
                .frame(height: 200)
                .foregroundColor(.ncNeuralText)
            } else {
                // Fallback for older iOS versions
                SimpleLineChart(results: results)
                    .frame(height: 200)
            }
        }
        .padding()
        .background(Color.ncNeuralPath.opacity(0.3))
        .cornerRadius(16)
    }
}

// MARK: - Simple Line Chart (fallback)
struct SimpleLineChart: View {
    let results: [RoundResult]
    
    var body: some View {
        GeometryReader { geometry in
            let maxSpeed = results.compactMap { $0.reactionTime }.map { 1.0 / ($0 + 0.1) }.max() ?? 1.0
            let minSpeed = results.compactMap { $0.reactionTime }.map { 1.0 / ($0 + 0.1) }.min() ?? 0.0
            let speedRange = maxSpeed - minSpeed > 0 ? maxSpeed - minSpeed : 1.0
            
            Path { path in
                let points = results.enumerated().compactMap { index, result -> CGPoint? in
                    guard let reactionTime = result.reactionTime else { return nil }
                    let speed = 1.0 / (reactionTime + 0.1)
                    let normalizedSpeed = speedRange > 0 ? (speed - minSpeed) / speedRange : 0.5
                    let x = CGFloat(index) / CGFloat(max(results.count - 1, 1)) * geometry.size.width
                    let y = geometry.size.height * (1.0 - CGFloat(normalizedSpeed))
                    return CGPoint(x: x, y: y)
                }
                
                if !points.isEmpty {
                    path.move(to: points[0])
                    for point in points.dropFirst() {
                        path.addLine(to: point)
                    }
                }
            }
            .stroke(Color.ncNeuralSpark, lineWidth: 2)
            
            // Draw points
            ForEach(Array(results.enumerated()), id: \.offset) { index, result in
                if let reactionTime = result.reactionTime {
                    let speed = 1.0 / (reactionTime + 0.1)
                    let normalizedSpeed = speedRange > 0 ? (speed - minSpeed) / speedRange : 0.5
                    let x = CGFloat(index) / CGFloat(max(results.count - 1, 1)) * geometry.size.width
                    let y = geometry.size.height * (1.0 - CGFloat(normalizedSpeed))
                    
                    Circle()
                        .fill(result.cognitiveCorrect ? Color.ncNeuralSpark : Color.red)
                        .frame(width: 8, height: 8)
                        .position(x: x, y: y)
                }
            }
        }
    }
}

// MARK: - Performance Comparison
struct PerformanceComparison: View {
    let results: [RoundResult]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Physical vs Cognitive Performance")
                .font(.headline)
                .foregroundColor(.ncNeuralSpark)
            
            if #available(iOS 16.0, *) {
                Chart {
                    ForEach(Array(results.enumerated()), id: \.offset) { index, result in
                        // Physical (bars)
                        BarMark(
                            x: .value("Round", index + 1),
                            y: .value("Physical", result.physicalDuration)
                        )
                        .foregroundStyle(Color.ncNeuralPath)
                        
                        // Cognitive (line)
                        if let reactionTime = result.reactionTime {
                            LineMark(
                                x: .value("Round", index + 1),
                                y: .value("Cognitive", reactionTime * 10)
                            )
                            .foregroundStyle(Color.ncNeuralSpark)
                            .interpolationMethod(.catmullRom)
                        }
                    }
                }
                .frame(height: 200)
            } else {
                // Fallback chart
                SimpleComparisonChart(results: results)
                    .frame(height: 200)
            }
        }
        .padding()
        .background(Color.ncNeuralPath.opacity(0.3))
        .cornerRadius(16)
    }
}

// MARK: - Simple Comparison Chart (fallback)
struct SimpleComparisonChart: View {
    let results: [RoundResult]
    
    var body: some View {
        GeometryReader { geometry in
            let maxDuration = results.map { $0.physicalDuration }.max() ?? 60.0
            let maxReaction = results.compactMap { $0.reactionTime }.map { $0 * 10 }.max() ?? 200.0
            let maxValue = max(maxDuration, maxReaction)
            
            HStack(spacing: 4) {
                ForEach(Array(results.enumerated()), id: \.offset) { index, result in
                    VStack(spacing: 2) {
                        // Physical bar
                        Rectangle()
                            .fill(Color.ncNeuralPath)
                            .frame(
                                width: max(geometry.size.width / CGFloat(results.count) - 8, 4),
                                height: CGFloat(result.physicalDuration / maxValue) * geometry.size.height * 0.8
                            )
                        
                        // Cognitive dot
                        if let reactionTime = result.reactionTime {
                            Circle()
                                .fill(Color.ncNeuralSpark)
                                .frame(width: 6, height: 6)
                                .offset(y: -CGFloat(reactionTime * 10 / maxValue) * geometry.size.height * 0.8)
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Metrics Summary
struct MetricsSummary: View {
    let metrics: CircuitMetrics
    let results: [RoundResult]
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Session Summary")
                .font(.headline)
                .foregroundColor(.ncNeuralSpark)
            
            HStack(spacing: 20) {
                MetricCard(
                    title: "Physical Score",
                    value: String(format: "%.1f%%", metrics.physicalScore * 100),
                    color: .ncNeuralText
                )
                
                MetricCard(
                    title: "Cognitive Score",
                    value: String(format: "%.1f%%", metrics.cognitiveScore * 100),
                    color: .ncNeuralSpark
                )
            }
            
            HStack(spacing: 20) {
                MetricCard(
                    title: "Accuracy",
                    value: String(format: "%.1f%%", metrics.accuracyRate * 100),
                    color: .ncNeuralText
                )
                
                MetricCard(
                    title: "Fatigue Index",
                    value: String(format: "%.2f", metrics.fatigueIndex),
                    color: .ncNeuralText
                )
            }
            
            if !metrics.reactionTimes.isEmpty {
                MetricCard(
                    title: "Avg Reaction Time",
                    value: String(format: "%.2fs", metrics.reactionTimes.reduce(0, +) / Double(metrics.reactionTimes.count)),
                    color: .ncNeuralSpark
                )
            }
        }
        .padding()
        .background(Color.ncNeuralPath.opacity(0.3))
        .cornerRadius(16)
    }
}

struct MetricCard: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.caption)
                .foregroundColor(.ncNeuralText)
            
            Text(value)
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.ncNeuralDark.opacity(0.5))
        .cornerRadius(12)
    }
}