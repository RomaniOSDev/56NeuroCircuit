//
//  HomeViewWrappers.swift
//  56NeuroCircuit
//
//  Created by Роман Главацкий on 17.01.2026.
//

import SwiftUI

// MARK: - Wrapper Views with Close Button
struct TrainingProgramsViewWithClose: View {
    @Binding var isPresented: Bool
    
    var body: some View {
        NavigationView {
            TrainingProgramsView()
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button(action: {
                            isPresented = false
                        }) {
                            HStack {
                                Image(systemName: "xmark.circle.fill")
                                Text("Close")
                            }
                            .foregroundColor(.ncNeuralSpark)
                        }
                    }
                }
        }
    }
}

struct CognitiveGamesLibraryWithClose: View {
    @Binding var isPresented: Bool
    
    var body: some View {
        NavigationView {
            CognitiveGamesLibrary()
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button(action: {
                            isPresented = false
                        }) {
                            HStack {
                                Image(systemName: "chevron.left")
                                Text("Back")
                            }
                            .foregroundColor(.ncNeuralSpark)
                        }
                    }
                }
        }
    }
}

struct TrainingHistoryViewWithClose: View {
    @Binding var isPresented: Bool
    
    var body: some View {
        NavigationView {
            TrainingHistoryView()
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button(action: {
                            isPresented = false
                        }) {
                            HStack {
                                Image(systemName: "chevron.left")
                                Text("Back")
                            }
                            .foregroundColor(.ncNeuralSpark)
                        }
                    }
                }
        }
    }
}