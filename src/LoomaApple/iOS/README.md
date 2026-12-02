# Looma - Mindful Reflection & Meditation App

A beautiful, mindful reflection and meditation app built with SwiftUI and SwiftData. Looma helps you track your emotional journey, practice guided breathing exercises, and gain insights into your mental wellness.

## Prototype features

The Xcode project builds the iOS app. The watchOS and widget sources require their own targets.

### Mindful Breathing
- **Multiple Breathing Patterns**: Default, Box Breathing, 4-7-8 Technique, Deep Relaxation, and Energizing
- **Guided Animation**: Beautiful visual breathing guide with customizable patterns
- **Pattern Selection**: Choose the breathing technique that suits your needs

### Reflection Journaling
- **Mood Tracking**: 12 different mood types with emoji indicators
- **Intensity Scale**: Rate your emotional intensity (1-10)
- **Rich Text Input**: Write detailed reflections with auto-save
- **Custom Tags**: Organize your thoughts with tags

### Insights & Analytics
- **Mood Distribution**: Visualize your emotional patterns with charts
- **Intensity Trends**: Track your emotional intensity over time
- **Streak Tracking**: Build a daily reflection habit
- **Statistics Dashboard**: Comprehensive view of your journey

### Data Sync & Export
- **iCloud Sync**: Seamless synchronization across all your devices
- **Data Export**: Export your reflections in JSON, TXT, or CSV format
- **Privacy First**: All data stored locally with optional cloud sync

### Multi-platform Support
- **iOS & iPadOS**: Full-featured mobile experience
- **macOS**: Desktop app with split-view history sidebar
- **watchOS**: Quick check-ins and breathing exercises on your wrist (code ready)
- **Widgets**: Home screen widgets for quick access (code ready)

### Internationalization
- **English** (en)
- **简体中文** (Simplified Chinese)
- **繁體中文** (Traditional Chinese)
- **日本語** (Japanese)

### Smart Notifications
- **Daily Reminders**: Schedule custom reflection reminders
- **Streak Alerts**: Get notified to maintain your streak
- **Customizable Timing**: Set reminders that fit your schedule

## Technical Stack

- **UI Framework**: SwiftUI
- **Data Persistence**: SwiftData with CloudKit integration
- **Charts**: Apple Charts framework
- **Platform Support**: iOS 26 or later for the Looma Xcode target
- **Architecture**: MVVM with ObservableObject
- **Code Quality**: SwiftLint for consistent code style

## Getting Started

### Prerequisites

- Xcode 26.0.1 or later
- iOS 26 or later

### Installation

1. Clone the repository:
```bash
git clone https://github.com/nesnilnehc/Looma.git
cd Looma
```

2. Open the project:
```bash
open src/LoomaApple/iOS/Looma.xcodeproj
```

3. Install SwiftLint (optional but recommended):
```bash
brew install swiftlint
```
See [SWIFTLINT_SETUP.md](SWIFTLINT_SETUP.md) for detailed setup instructions.

4. Build and run:
- Select your target device or simulator
- Press `Cmd + R` to build and run

## Project Structure

```
Looma/
├── Models/              # Data models
│   ├── ReflectionEntry.swift
│   ├── MoodType.swift
│   └── BreathingPattern.swift
├── Views/               # SwiftUI views
│   ├── MainFlowView.swift
│   ├── ReflectionInputView.swift
│   ├── BreathingRingView.swift
│   ├── StatisticsView.swift
│   └── MoodPickerView.swift
├── Storage/             # Data persistence
│   ├── ReflectionStore.swift
│   └── ExportManager.swift
├── Services/            # Business logic
│   └── NotificationManager.swift
├── Widgets/             # Home screen widgets
│   └── LoomaWidget.swift
├── Watch/               # watchOS app
│   └── WatchBreathingView.swift
├── Resources/           # Assets and localization
│   └── Localizable.xcstrings
└── Utilities/           # Helper functions
    └── LocalizationHelper.swift
```

## Implementation Summary

### Completed Features

#### Short-term (Weeks 1-2)
1. **Mood Tracking System** - Complete emotion classification with 12 mood types
2. **Mood Picker UI** - Beautiful grid layout with intensity slider
3. **Dark Mode** - Full system-level dark mode support
4. **Data Export** - JSON, TXT, and CSV export with ExportManager

#### Mid-term (Months 1-2)
5. **iCloud Sync** - SwiftData CloudKit integration
6. **Breathing Patterns** - 5 different guided meditation modes
7. **Local Notifications** - Daily reminders and streak notifications
8. **Statistics Dashboard** - Charts, trends, and insights

#### Long-term (Months 3-6)
9. **Apple Watch** - Ready-to-use Watch app code
10. **Widgets** - Home screen widget implementation
11. **Internationalization** - 4 languages support (EN, ZH-CN, ZH-TW, JA)

#### Code Quality
12. **SwiftLint** - Complete configuration and setup guide

### Setup Required

Some features require additional Xcode configuration:

1. **iCloud Sync**: Enable CloudKit capability in Xcode
2. **Notifications**: Add notification permissions in Info.plist
3. **Widget Extension**: Create Widget Extension target
4. **Watch App**: Create watchOS App target

See individual setup guides for detailed instructions.

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the project
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

### Code Style

This project uses SwiftLint to enforce consistent code style. Please run `swiftlint` before submitting PRs.

## License

This project is licensed under the MIT License.

## Acknowledgments

- Icons and SF Symbols by Apple
- Inspiration from mindfulness and meditation practices
- SwiftUI and SwiftData frameworks by Apple

---

**Made with SwiftUI**
