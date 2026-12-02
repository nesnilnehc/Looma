//
//  MoodType.swift
//  Looma
//
//  Created by NESNILNEHC on 2025/10/30.
//

import Foundation
import SwiftUI

enum MoodType: String, Codable, CaseIterable, Identifiable {
    case joyful = "joyful"
    case calm = "calm"
    case grateful = "grateful"
    case excited = "excited"
    case peaceful = "peaceful"
    case anxious = "anxious"
    case sad = "sad"
    case stressed = "stressed"
    case angry = "angry"
    case lonely = "lonely"
    case confused = "confused"
    case neutral = "neutral"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .joyful: return "Joyful"
        case .calm: return "Calm"
        case .grateful: return "Grateful"
        case .excited: return "Excited"
        case .peaceful: return "Peaceful"
        case .anxious: return "Anxious"
        case .sad: return "Sad"
        case .stressed: return "Stressed"
        case .angry: return "Angry"
        case .lonely: return "Lonely"
        case .confused: return "Confused"
        case .neutral: return "Neutral"
        }
    }

    var emoji: String {
        switch self {
        case .joyful: return "😊"
        case .calm: return "😌"
        case .grateful: return "🙏"
        case .excited: return "🤩"
        case .peaceful: return "☮️"
        case .anxious: return "😰"
        case .sad: return "😢"
        case .stressed: return "😫"
        case .angry: return "😤"
        case .lonely: return "😔"
        case .confused: return "😕"
        case .neutral: return "😐"
        }
    }

    var color: Color {
        switch self {
        case .joyful: return .yellow
        case .calm: return .blue
        case .grateful: return .purple
        case .excited: return .orange
        case .peaceful: return .green
        case .anxious: return .orange.opacity(0.7)
        case .sad: return .blue.opacity(0.6)
        case .stressed: return .red.opacity(0.7)
        case .angry: return .red
        case .lonely: return .gray
        case .confused: return .brown
        case .neutral: return .secondary
        }
    }

    // Group moods by category
    static var positiveMoods: [MoodType] {
        [.joyful, .calm, .grateful, .excited, .peaceful]
    }

    static var negativeMoods: [MoodType] {
        [.anxious, .sad, .stressed, .angry, .lonely, .confused]
    }

    static var neutralMoods: [MoodType] {
        [.neutral]
    }
}
