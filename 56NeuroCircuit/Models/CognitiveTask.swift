//
//  CognitiveTask.swift
//  56NeuroCircuit
//
//  Created by Роман Главацкий on 17.01.2026.
//

import Foundation

enum CognitiveTaskType: String, CaseIterable, Identifiable {
    case arithmetic = "Arithmetic"
    case sequences = "Sequences"
    case reaction = "Reaction"
    case memory = "Memory"
    
    var id: String { rawValue }
    
    var description: String {
        switch self {
        case .arithmetic:
            return "Quick math calculations"
        case .sequences:
            return "Pattern recognition and completion"
        case .reaction:
            return "Speed and accuracy challenges"
        case .memory:
            return "Short-term memory tasks"
        }
    }
}

enum Difficulty: String, CaseIterable {
    case easy = "Easy"
    case medium = "Medium"
    case hard = "Hard"
}

struct CognitiveBlock {
    let type: CognitiveTaskType
    let difficulty: Difficulty
    let timeLimit: TimeInterval // in seconds
}

protocol CognitiveTask {
    var id: UUID { get }
    var type: CognitiveTaskType { get }
    var difficulty: Difficulty { get }
    var question: String { get }
    var correctAnswer: String { get }
    var options: [String]? { get }
}

// MARK: - Arithmetic Task
struct ArithmeticTask: CognitiveTask {
    let id = UUID()
    let type: CognitiveTaskType = .arithmetic
    let difficulty: Difficulty
    
    let operand1: Int
    let operand2: Int
    let operation: Operation
    
    enum Operation: String {
        case add = "+"
        case subtract = "-"
        case multiply = "×"
        case divide = "÷"
    }
    
    var question: String {
        "\(operand1) \(operation.rawValue) \(operand2) = ?"
    }
    
    var correctAnswer: String {
        let result: Int
        switch operation {
        case .add:
            result = operand1 + operand2
        case .subtract:
            result = operand1 - operand2
        case .multiply:
            result = operand1 * operand2
        case .divide:
            result = operand1 / operand2
        }
        return String(result)
    }
    
    var options: [String]? {
        let correct = Int(correctAnswer) ?? 0
        let range = difficulty == .easy ? 5 : difficulty == .medium ? 10 : 20
        var opts = [correct]
        
        while opts.count < 4 {
            let random = correct + Int.random(in: -range...range)
            if !opts.contains(random) && random >= 0 {
                opts.append(random)
            }
        }
        
        return opts.shuffled().map { String($0) }
    }
    
    static func generate(difficulty: Difficulty) -> ArithmeticTask {
        let (range1, range2): (ClosedRange<Int>, ClosedRange<Int>)
        let operations: [Operation]
        
        switch difficulty {
        case .easy:
            range1 = 1...20
            range2 = 1...20
            operations = [.add, .subtract]
        case .medium:
            range1 = 10...50
            range2 = 10...50
            operations = [.add, .subtract, .multiply]
        case .hard:
            range1 = 20...100
            range2 = 20...100
            operations = [.add, .subtract, .multiply]
        }
        
        return ArithmeticTask(
            difficulty: difficulty,
            operand1: Int.random(in: range1),
            operand2: Int.random(in: range2),
            operation: operations.randomElement() ?? .add
        )
    }
}

// MARK: - Sequence Task
struct SequenceTask: CognitiveTask {
    let id = UUID()
    let type: CognitiveTaskType = .sequences
    let difficulty: Difficulty
    
    let sequence: [Int]
    let answer: Int
    
    var question: String {
        let displayed = sequence.map { String($0) }.joined(separator: ", ")
        return "[ \(displayed), ? ]"
    }
    
    var correctAnswer: String {
        String(answer)
    }
    
    var options: [String]? {
        let range = difficulty == .easy ? 5 : difficulty == .medium ? 10 : 20
        var opts = [answer]
        
        while opts.count < 4 {
            let random = answer + Int.random(in: -range...range)
            if !opts.contains(random) {
                opts.append(random)
            }
        }
        
        return opts.shuffled().map { String($0) }
    }
    
    static func generate(difficulty: Difficulty) -> SequenceTask {
        let pattern: [Int]
        let next: Int
        
        switch difficulty {
        case .easy:
            // Simple arithmetic progression
            let start = Int.random(in: 1...10)
            let step = Int.random(in: 2...5)
            pattern = [start, start + step, start + step * 2]
            next = start + step * 3
        case .medium:
            // Geometric or more complex
            let start = Int.random(in: 1...10)
            let multiplier = Int.random(in: 2...4)
            pattern = [start, start * multiplier, start * multiplier * multiplier]
            next = start * multiplier * multiplier * multiplier
        case .hard:
            // Alternating pattern
            let a = Int.random(in: 1...10)
            let b = Int.random(in: 1...10)
            pattern = [a, b, a * 2, b * 2]
            next = a * 3
        }
        
        return SequenceTask(difficulty: difficulty, sequence: pattern, answer: next)
    }
}