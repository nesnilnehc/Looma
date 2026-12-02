//
//  BreathingPattern.swift
//  Looma
//
//  Created by NESNILNEHC on 2025/10/30.
//

import Foundation
import SwiftUI

enum BreathingPattern: String, CaseIterable, Identifiable {
    case defaultPattern = "default"
    case boxBreathing = "box"
    case deepRelaxation = "relaxation"
    case energizing = "energizing"
    case fourSevenEight = "478"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .defaultPattern: return "Default"
        case .boxBreathing: return "Box Breathing"
        case .deepRelaxation: return "Deep Relaxation"
        case .energizing: return "Energizing"
        case .fourSevenEight: return "4-7-8 Technique"
        }
    }

    var description: String {
        switch self {
        case .defaultPattern:
            return "Simple inhale and exhale pattern for mindful breathing"
        case .boxBreathing:
            return "Equal timing for calm and focus. Used by Navy SEALs"
        case .deepRelaxation:
            return "Longer exhales to activate relaxation response"
        case .energizing:
            return "Faster pace to boost energy and alertness"
        case .fourSevenEight:
            return "Dr. Weil's technique for reducing anxiety and sleep"
        }
    }

    var icon: String {
        switch self {
        case .defaultPattern: return "circle.dashed"
        case .boxBreathing: return "square.dashed"
        case .deepRelaxation: return "moon.stars.fill"
        case .energizing: return "bolt.fill"
        case .fourSevenEight: return "waveform.path"
        }
    }

    var color: Color {
        switch self {
        case .defaultPattern: return .blue
        case .boxBreathing: return .purple
        case .deepRelaxation: return .indigo
        case .energizing: return .orange
        case .fourSevenEight: return .teal
        }
    }

    // Breathing timings in seconds
    var inhale: Double {
        switch self {
        case .defaultPattern: return 3.0
        case .boxBreathing: return 4.0
        case .deepRelaxation: return 4.0
        case .energizing: return 2.0
        case .fourSevenEight: return 4.0
        }
    }

    var hold: Double {
        switch self {
        case .defaultPattern: return 0.0
        case .boxBreathing: return 4.0
        case .deepRelaxation: return 2.0
        case .energizing: return 0.0
        case .fourSevenEight: return 7.0
        }
    }

    var exhale: Double {
        switch self {
        case .defaultPattern: return 3.0
        case .boxBreathing: return 4.0
        case .deepRelaxation: return 6.0
        case .energizing: return 2.0
        case .fourSevenEight: return 8.0
        }
    }

    var holdAfterExhale: Double {
        switch self {
        case .defaultPattern: return 0.0
        case .boxBreathing: return 4.0
        case .deepRelaxation: return 0.0
        case .energizing: return 0.0
        case .fourSevenEight: return 0.0
        }
    }

    var totalCycleDuration: Double {
        return inhale + hold + exhale + holdAfterExhale
    }

    var recommendedCycles: Int {
        switch self {
        case .defaultPattern: return 3
        case .boxBreathing: return 4
        case .deepRelaxation: return 5
        case .energizing: return 10
        case .fourSevenEight: return 4
        }
    }
}
