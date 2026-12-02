# Xcode Configuration Guide

This guide covers the manual Xcode configurations needed to enable all features of the Looma app.

## 📋 Table of Contents

1. [iCloud Sync Setup](#icloud-sync-setup)
2. [Notifications Setup](#notifications-setup)
3. [Widget Extension](#widget-extension)
4. [Apple Watch App](#apple-watch-app)
5. [SwiftLint Integration](#swiftlint-integration)

---

## 1. iCloud Sync Setup

### Enable CloudKit Capability

1. Open `Looma.xcodeproj` in Xcode
2. Select the **Looma** target
3. Go to **Signing & Capabilities** tab
4. Click **+ Capability**
5. Add **iCloud**
6. Check **CloudKit**
7. Click **+** to add a CloudKit container
8. Name it: `iCloud.top.thgilrats.Looma` (or your bundle identifier)

### Update App Group (Optional, for Widget sharing)

1. In **Signing & Capabilities**, add **App Groups**
2. Click **+** and create: `group.top.thgilrats.Looma`

### Test iCloud Sync

1. Build and run on two devices with the same Apple ID
2. Create a reflection on device 1
3. Force quit and relaunch on device 2
4. Verify the reflection appears

**Note**: iCloud sync is already implemented in code (`LoomaApp.swift:19`), you just need to enable the capability.

---

## 2. Notifications Setup

### Add Notification Capability

1. Select the **Looma** target
2. Go to **Signing & Capabilities**
3. Add **Push Notifications** capability (for future remote notifications)

### Update Info.plist

Add the following keys:

```xml
<key>UIBackgroundModes</key>
<array>
    <string>remote-notification</string>
</array>
```

### Test Notifications

1. Run the app
2. Navigate to Settings (add a settings view if not present)
3. Enable daily reminders
4. Grant notification permissions when prompted
5. Test with "Test Notification" button in `NotificationSettingsView`

**Implementation**: `NotificationManager.swift` is ready to use.

---

## 3. Widget Extension

### Create Widget Extension Target

1. In Xcode, go to **File > New > Target**
2. Choose **Widget Extension**
3. Name it: **LoomaWidget**
4. Language: Swift
5. Check **Include Configuration Intent** (optional)
6. Click **Finish**
7. Activate the scheme when prompted

### Configure Widget Target

1. Select **LoomaWidget** target
2. Set **iOS Deployment Target** to 17.0+
3. Go to **Signing & Capabilities**
4. Add **App Groups** capability
5. Enable the same group: `group.top.thgilrats.Looma`

### Add Widget Code

1. Replace the default `LoomaWidget.swift` content with the code from:
   `/Looma/Widgets/LoomaWidget.swift`

2. Add shared model files to both targets:
   - Right-click `ReflectionEntry.swift`
   - Check **Target Membership** for both **Looma** and **LoomaWidget**
   - Repeat for `MoodType.swift`

### Update Widget to Access SwiftData

```swift
// In LoomaWidget.swift, add ModelContainer setup
let container = try! ModelContainer(
    for: ReflectionEntry.self,
    configurations: ModelConfiguration(
        groupContainer: .identifier("group.top.thgilrats.Looma")
    )
)
```

### Test Widget

1. Build and run the Widget scheme
2. Long-press on home screen
3. Tap **+** to add widget
4. Find **Looma** in the widget gallery
5. Add Small, Medium, or Large widget

---

## 4. Apple Watch App

### Create watchOS App Target

1. In Xcode, **File > New > Target**
2. Choose **Watch App**
3. Name it: **Looma Watch App**
4. Select **SwiftUI App**
5. Click **Finish**

### Configure Watch Target

1. Select **Looma Watch App** target
2. Set **watchOS Deployment Target** to 10.0+
3. Add **App Groups** capability (same group as main app)

### Add Watch Code

1. Copy code from `/Looma/Watch/WatchBreathingView.swift`
2. Create new file in Watch target: `WatchBreathingView.swift`
3. Add shared models to Watch target:
   - `MoodType.swift`
   - `BreathingPattern.swift`
   - `ReflectionEntry.swift`

### Create Watch App Structure

```swift
// Watch App Main View
import SwiftUI

@main
struct LoomaWatchApp: App {
    var body: some Scene {
        WindowGroup {
            NavigationStack {
                WatchMainView()
            }
        }
    }
}

struct WatchMainView: View {
    var body: some View {
        List {
            NavigationLink("Breathe") {
                WatchBreathingView()
            }
            NavigationLink("Quick Check-In") {
                WatchQuickReflectionView()
            }
        }
        .navigationTitle("Looma")
    }
}
```

### Test Watch App

1. Select **Looma Watch App** scheme
2. Choose Apple Watch simulator
3. Build and run

---

## 5. SwiftLint Integration

### Install SwiftLint

```bash
# Using Homebrew
brew install swiftlint

# Or using Mint
mint install realm/SwiftLint
```

### Add Build Phase

1. Select **Looma** target
2. Go to **Build Phases**
3. Click **+** and select **New Run Script Phase**
4. Rename to "SwiftLint"
5. Add script:

```bash
if which swiftlint >/dev/null; then
  swiftlint
else
  echo "warning: SwiftLint not installed"
fi
```

6. **Important**: Drag "SwiftLint" phase **before** "Compile Sources"
7. Check **Based on dependency analysis** for faster builds

### Verify SwiftLint

1. Build the project (`Cmd + B`)
2. Check the build log for SwiftLint output
3. Fix any warnings/errors

See [SWIFTLINT_SETUP.md](SWIFTLINT_SETUP.md) for detailed configuration.

---

## 🎯 Verification Checklist

After completing the setup, verify each feature:

- [ ] **iCloud Sync**: Create reflection on one device, see it on another
- [ ] **Notifications**: Schedule a reminder and receive it
- [ ] **Widget**: Add widget to home screen, see latest reflection
- [ ] **Watch App**: Open app on Apple Watch, use breathing feature
- [ ] **SwiftLint**: Build project without errors

---

## 🐛 Troubleshooting

### iCloud not syncing
- Ensure both devices are signed in with the same Apple ID
- Check iCloud storage availability
- Verify CloudKit Dashboard for container status

### Widget not updating
- Check App Groups are correctly configured
- Verify shared data access
- Try removing and re-adding widget

### Watch app not installing
- Ensure Watch is paired and unlocked
- Check watchOS version compatibility
- Try cleaning build folder (`Cmd + Shift + K`)

### SwiftLint errors
- Run `swiftlint --fix` to auto-correct
- Check `.swiftlint.yml` configuration
- Disable problematic rules temporarily

---

## 📚 Additional Resources

- [Apple CloudKit Documentation](https://developer.apple.com/icloud/cloudkit/)
- [WidgetKit Documentation](https://developer.apple.com/documentation/widgetkit)
- [WatchKit Documentation](https://developer.apple.com/documentation/watchkit)
- [SwiftLint GitHub](https://github.com/realm/SwiftLint)

---

## 🆘 Need Help?

If you encounter issues:

1. Check the error messages in Xcode
2. Clean build folder (`Cmd + Shift + K`)
3. Restart Xcode
4. Check Apple Developer documentation
5. Open an issue on GitHub with details

---

**Good luck with your setup! 🚀**
