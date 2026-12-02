//
//  RootTabView.swift
//  Looma
//
//  Created by NESNILNEHC on 2025/10/30.
//

import SwiftUI
import SwiftData

struct RootTabView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var store: ReflectionStore

    @State private var allEntries: [ReflectionEntry] = []

    init() {
        let tempContext = ModelContext(try! ModelContainer(for: ReflectionEntry.self))
        _store = StateObject(wrappedValue: ReflectionStore(modelContext: tempContext))
    }

    var body: some View {
        TabView {
            MainFlowView()
                .tabItem {
                    Label("Reflect", systemImage: "heart.text.square.fill")
                }

            StatisticsView(entries: allEntries)
                .tabItem {
                    Label("Insights", systemImage: "chart.bar.fill")
                }
        }
        .onAppear {
            store.modelContext = modelContext
            Task {
                await loadEntries()
            }
        }
    }

    private func loadEntries() async {
        do {
            let entries = try await store.getAll()
            await MainActor.run {
                allEntries = entries
            }
        } catch {
            print("Failed to load entries: \(error)")
        }
    }
}

#Preview {
    RootTabView()
        .modelContainer(for: ReflectionEntry.self)
}
