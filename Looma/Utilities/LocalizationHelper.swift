//
//  LocalizationHelper.swift
//  Looma
//
//  Created by NESNILNEHC on 2025/10/30.
//

import Foundation
import SwiftUI

// Localization keys
enum L10n {
    // Common
    static let skip = NSLocalizedString("Skip", comment: "Skip button")
    static let save = NSLocalizedString("Save", comment: "Save button")
    static let cancel = NSLocalizedString("Cancel", comment: "Cancel button")
    static let export = NSLocalizedString("Export", comment: "Export button")

    // Reflection Input
    static let howAreYouFeeling = NSLocalizedString("How are you feeling?", comment: "Mood picker title")
    static let reflectionPrompt = NSLocalizedString("Take a moment to reflect on your thoughts and feelings", comment: "Reflection prompt")
    static let writeThoughts = NSLocalizedString("Write your thoughts here...", comment: "Placeholder text")
    static let confirmAndSave = NSLocalizedString("Confirm & Save", comment: "Confirm button")

    // Tabs
    static let reflect = NSLocalizedString("Reflect", comment: "Reflect tab")
    static let insights = NSLocalizedString("Insights", comment: "Insights tab")

    // Statistics
    static let yourJourney = NSLocalizedString("Your Journey", comment: "Statistics title")
    static let insightsFromReflections = NSLocalizedString("Insights from your reflections", comment: "Statistics subtitle")
    static let totalEntries = NSLocalizedString("Total Entries", comment: "Total entries stat")
    static let avgIntensity = NSLocalizedString("Avg Intensity", comment: "Average intensity stat")
    static let currentStreak = NSLocalizedString("Current Streak", comment: "Current streak stat")
    static let moodDistribution = NSLocalizedString("Mood Distribution", comment: "Mood distribution chart title")

    // Moods - with localized names
    enum Moods {
        static func localized(_ mood: MoodType) -> String {
            switch mood {
            case .joyful:
                return NSLocalizedString("Joyful", comment: "Joyful mood")
            case .calm:
                return NSLocalizedString("Calm", comment: "Calm mood")
            case .grateful:
                return NSLocalizedString("Grateful", comment: "Grateful mood")
            case .excited:
                return NSLocalizedString("Excited", comment: "Excited mood")
            case .peaceful:
                return NSLocalizedString("Peaceful", comment: "Peaceful mood")
            case .anxious:
                return NSLocalizedString("Anxious", comment: "Anxious mood")
            case .sad:
                return NSLocalizedString("Sad", comment: "Sad mood")
            case .stressed:
                return NSLocalizedString("Stressed", comment: "Stressed mood")
            case .angry:
                return NSLocalizedString("Angry", comment: "Angry mood")
            case .lonely:
                return NSLocalizedString("Lonely", comment: "Lonely mood")
            case .confused:
                return NSLocalizedString("Confused", comment: "Confused mood")
            case .neutral:
                return NSLocalizedString("Neutral", comment: "Neutral mood")
            }
        }
    }

    // Breathing Patterns
    enum BreathingPatterns {
        static func localized(_ pattern: BreathingPattern) -> String {
            switch pattern {
            case .defaultPattern:
                return NSLocalizedString("Default", comment: "Default breathing pattern")
            case .boxBreathing:
                return NSLocalizedString("Box Breathing", comment: "Box breathing pattern")
            case .deepRelaxation:
                return NSLocalizedString("Deep Relaxation", comment: "Deep relaxation pattern")
            case .energizing:
                return NSLocalizedString("Energizing", comment: "Energizing pattern")
            case .fourSevenEight:
                return NSLocalizedString("4-7-8 Technique", comment: "4-7-8 breathing technique")
            }
        }

        static func description(_ pattern: BreathingPattern) -> String {
            switch pattern {
            case .defaultPattern:
                return NSLocalizedString("Simple inhale and exhale pattern for mindful breathing", comment: "Default pattern description")
            case .boxBreathing:
                return NSLocalizedString("Equal timing for calm and focus. Used by Navy SEALs", comment: "Box breathing description")
            case .deepRelaxation:
                return NSLocalizedString("Longer exhales to activate relaxation response", comment: "Deep relaxation description")
            case .energizing:
                return NSLocalizedString("Faster pace to boost energy and alertness", comment: "Energizing description")
            case .fourSevenEight:
                return NSLocalizedString("Dr. Weil's technique for reducing anxiety and sleep", comment: "4-7-8 description")
            }
        }
    }
}

// Extension for easy localization in SwiftUI
extension String {
    var localized: String {
        NSLocalizedString(self, comment: "")
    }

    func localized(with arguments: CVarArg...) -> String {
        String(format: NSLocalizedString(self, comment: ""), arguments: arguments)
    }
}

// Language selection view
struct LanguageSettingsView: View {
    @AppStorage("app_language") private var selectedLanguage = "en"

    let supportedLanguages: [(code: String, name: String, nativeName: String)] = [
        ("en", "English", "English"),
        ("zh-Hans", "Chinese (Simplified)", "简体中文"),
        ("zh-Hant", "Chinese (Traditional)", "繁體中文"),
        ("ja", "Japanese", "日本語")
    ]

    var body: some View {
        List {
            Section {
                ForEach(supportedLanguages, id: \.code) { language in
                    Button {
                        selectedLanguage = language.code
                        // Note: Changing app language requires app restart
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(language.nativeName)
                                    .font(.body)
                                Text(language.name)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }

                            Spacer()

                            if selectedLanguage == language.code {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.accentColor)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            } header: {
                Text("App Language")
            } footer: {
                Text("App needs to restart for language changes to take effect")
                    .font(.caption)
            }
        }
        .navigationTitle("Language")
    }
}

#Preview {
    NavigationStack {
        LanguageSettingsView()
    }
}
