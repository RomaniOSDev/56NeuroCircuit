//
//  Color+Neural.swift
//  56NeuroCircuit
//
//  Created by Роман Главацкий on 17.01.2026.
//

import SwiftUI

extension Color {
    /// #090F1E - Абсолютная глубина, фон «ментального пространства»
    static let ncNeuralDark = Color(hex: "090F1E")
    
    /// #1A2339 - Цвет нейронных связей, фона задач, интерфейсных панелей
    static let ncNeuralPath = Color(hex: "1A2339")
    
    /// #8A9DB8 - Светлый цвет для текста на темном фоне
    static let ncNeuralText = Color(hex: "8A9DB8")
    
    /// #01A2FF - Цвет активации, правильных ответов, вспышек нейронов
    static let ncNeuralSpark = Color(hex: "01A2FF")
    
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}