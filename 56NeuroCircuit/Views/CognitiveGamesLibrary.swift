//
//  CognitiveGamesLibrary.swift
//  56NeuroCircuit
//
//  Created by Роман Главацкий on 17.01.2026.
//

import SwiftUI

struct CognitiveGamesLibrary: View {
    @State private var selectedCategory: CognitiveGame.GameCategory? = nil
    @State private var searchText = ""
    @State private var selectedGame: CognitiveGame?
    
    private var filteredGames: [CognitiveGame] {
        var games = CognitiveGame.library
        
        if let category = selectedCategory {
            games = games.filter { $0.category == category }
        }
        
        if !searchText.isEmpty {
            games = games.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.description.localizedCaseInsensitiveContains(searchText) ||
                $0.skill.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        return games
    }
    
    var body: some View {
        ZStack {
            Color.ncNeuralDark.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Search bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.ncNeuralText)
                    
                    TextField("Search games...", text: $searchText)
                        .foregroundColor(.white)
                }
                .padding()
                .background(Color.ncNeuralPath.opacity(0.3))
                .cornerRadius(12)
                .padding()
                
                // Category filter
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        CategoryFilterButton(
                            title: "All",
                            isSelected: selectedCategory == nil
                        ) {
                            selectedCategory = nil
                        }
                        
                        ForEach(CognitiveGame.GameCategory.allCases, id: \.self) { category in
                            CategoryFilterButton(
                                title: category.rawValue,
                                isSelected: selectedCategory == category
                            ) {
                                selectedCategory = category
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.bottom)
                
                // Games grid
                ScrollView {
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 16) {
                        ForEach(filteredGames) { game in
                            GameCard(game: game) {
                                selectedGame = game
                            }
                        }
                    }
                    .padding()
                }
            }
        }
        .navigationTitle("Cognitive Games")
        .navigationBarTitleDisplayMode(.large)
        .sheet(item: $selectedGame) { game in
            StandaloneGameView(game: game)
        }
    }
}

struct CategoryFilterButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(isSelected ? .ncNeuralDark : .ncNeuralPath)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.ncNeuralSpark : Color.ncNeuralPath.opacity(0.3))
                .cornerRadius(20)
        }
    }
}

struct GameCard: View {
    let game: CognitiveGame
    let onTap: () -> Void
    @State private var isPressed = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Icon
            HStack {
                Image(systemName: game.icon)
                    .font(.title)
                    .foregroundColor(.ncNeuralSpark)
                
                Spacer()
                
                DifficultyBadge(difficulty: game.difficulty)
            }
            
            // Name
            Text(game.name)
                .font(.headline)
                .foregroundColor(.white)
            
            // Description
            Text(game.description)
                .font(.caption)
                .foregroundColor(.ncNeuralText)
                .lineLimit(3)
            
            Spacer()
            
            // Skill
            HStack {
                Image(systemName: "brain.head.profile")
                    .font(.caption2)
                    .foregroundColor(.ncNeuralSpark)
                
                Text(game.skill)
                    .font(.caption2)
                    .foregroundColor(.ncNeuralText)
            }
            
            // Category
            Text(game.category.rawValue)
                .font(.caption2)
                .foregroundColor(.ncNeuralText)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.ncNeuralPath.opacity(0.3))
                .cornerRadius(8)
        }
        .padding()
        .frame(height: 220)
        .background(Color.ncNeuralPath.opacity(0.3))
        .cornerRadius(16)
        .scaleEffect(isPressed ? 0.95 : 1.0)
        .animation(.easeInOut(duration: 0.1), value: isPressed)
        .onTapGesture {
            withAnimation {
                isPressed = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation {
                    isPressed = false
                }
                onTap()
            }
        }
    }
}

struct DifficultyBadge: View {
    let difficulty: Difficulty
    
    var color: Color {
        switch difficulty {
        case .easy:
            return .green
        case .medium:
            return .orange
        case .hard:
            return .red
        }
    }
    
    var body: some View {
        Text(difficulty.rawValue)
            .font(.caption2)
            .fontWeight(.bold)
            .foregroundColor(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color.opacity(0.2))
            .cornerRadius(8)
    }
}