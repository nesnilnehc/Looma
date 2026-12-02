//
//  ReflectionStore.swift
//  Looma
//
//  Created by NESNILNEHC on 2025/10/29.
//

import Foundation
import SwiftData
import SwiftUI
import Combine

@MainActor
class ReflectionStore: ObservableObject {
    @Published var isLoading = false

    var modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func loadLatest() async -> ReflectionEntry? {
        isLoading = true
        defer { isLoading = false }

        let descriptor = FetchDescriptor<ReflectionEntry>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )

        do {
            let entries = try modelContext.fetch(descriptor)
            return entries.first
        } catch {
            print("Failed to load latest entry: \(error)")
            return nil
        }
    }

    func save(
        _ content: String,
        moodType: String? = nil,
        intensity: Int? = nil,
        tags: [String] = []
    ) async throws {
        guard !content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return
        }
        // Always create a new entry to preserve full history (no overwriting)
        let newEntry = ReflectionEntry(
            content: content,
            moodType: moodType,
            intensity: intensity,
            tags: tags
        )
        modelContext.insert(newEntry)

        // Save changes
        try modelContext.save()
    }

    func getAll() async throws -> [ReflectionEntry] {
        let descriptor = FetchDescriptor<ReflectionEntry>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )

        return try modelContext.fetch(descriptor)
    }

    func getDatabaseURL() -> URL? {
        // SwiftData stores data in the application's container
        // For backup/migration purposes, you can access it via ModelContainer's configuration
        return FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
    }
}

enum ReflectionStoreError: Error {
    case databaseNotInitialized
    case saveFailed
}
