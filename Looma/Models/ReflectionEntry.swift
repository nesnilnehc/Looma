//
//  ReflectionEntry.swift
//  Looma
//
//  Created by NESNILNEHC on 2025/10/29.
//

import Foundation
import SwiftData

@Model
final class ReflectionEntry {
    var content: String
    var createdAt: Date
    var updatedAt: Date

    // New properties for enhanced reflection tracking
    var moodType: String? // Store MoodType rawValue
    var intensity: Int? // 1-10 scale for mood intensity
    var tags: [String] = [] // Custom tags

    init(
        content: String,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        moodType: String? = nil,
        intensity: Int? = nil,
        tags: [String] = []
    ) {
        self.content = content
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.moodType = moodType
        self.intensity = intensity
        self.tags = tags
    }

    // Computed property for type-safe mood access
    var mood: MoodType? {
        get {
            guard let moodType = moodType else { return nil }
            return MoodType(rawValue: moodType)
        }
        set {
            moodType = newValue?.rawValue
        }
    }
}
