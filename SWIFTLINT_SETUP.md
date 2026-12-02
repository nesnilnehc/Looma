# SwiftLint Setup Guide for Looma

This guide will help you set up SwiftLint for the Looma project.

## Installation

### Option 1: Homebrew (Recommended)
```bash
brew install swiftlint
```

### Option 2: Mint
```bash
mint install realm/SwiftLint
```

### Option 3: CocoaPods
Add to your `Podfile`:
```ruby
pod 'SwiftLint'
```

## Xcode Integration

### Add Build Phase Script

1. Open `Looma.xcodeproj` in Xcode
2. Select the **Looma** target
3. Go to **Build Phases** tab
4. Click **+** and select **New Run Script Phase**
5. Rename it to "SwiftLint"
6. Add the following script:

```bash
if which swiftlint >/dev/null; then
  swiftlint
else
  echo "warning: SwiftLint not installed, download from https://github.com/realm/SwiftLint"
fi
```

7. **Important**: Drag the "SwiftLint" phase to be **before** "Compile Sources"
8. Check "Based on dependency analysis" for faster builds

### Auto-correct on Build (Optional)

To automatically fix violations during build, use this script instead:

```bash
if which swiftlint >/dev/null; then
  swiftlint --fix && swiftlint
else
  echo "warning: SwiftLint not installed"
fi
```

## Usage

### Command Line

```bash
# Lint all files
swiftlint

# Auto-correct violations
swiftlint --fix

# Lint specific file
swiftlint lint --path Looma/Views/MainFlowView.swift

# Generate HTML report
swiftlint lint --reporter html > swiftlint-report.html
```

### Xcode

After integration, SwiftLint will run automatically on each build and show warnings/errors in Xcode.

## Configuration

The `.swiftlint.yml` file in the project root contains all rules and configurations.

### Key Rules Enabled

- **Code Quality**: Force unwrapping warnings, cyclomatic complexity limits
- **Style**: Line length (120 chars), consistent spacing
- **Best Practices**: Prefer `isEmpty` over `count == 0`, avoid force casting
- **Organization**: MARK comments encouraged

### Custom Rules

1. **No Print Statements**: Discourages `print()` in favor of proper logging
2. **Complex Function Comments**: Encourages documentation for complex functions

## Disabling Rules

### In File
```swift
// swiftlint:disable rule_name
// Your code here
// swiftlint:enable rule_name
```

### For Single Line
```swift
let x = try! dangerousOperation() // swiftlint:disable:this force_try
```

### In Configuration
Edit `.swiftlint.yml`:
```yaml
disabled_rules:
  - rule_name_to_disable
```

## CI/CD Integration

### GitHub Actions Example

```yaml
- name: SwiftLint
  run: |
    brew install swiftlint
    swiftlint lint --reporter github-actions-logging
```

## Common Issues

### SwiftLint not found
Make sure SwiftLint is in your PATH:
```bash
which swiftlint
```

### Slow builds
Enable "Based on dependency analysis" in the build phase to only lint changed files.

### Too many warnings
Adjust severity in `.swiftlint.yml` or disable specific rules.

## Resources

- [SwiftLint GitHub](https://github.com/realm/SwiftLint)
- [SwiftLint Rules](https://realm.github.io/SwiftLint/rule-directory.html)
- [Configuration Guide](https://github.com/realm/SwiftLint#configuration)

## Recommended Workflow

1. **Before commit**: Run `swiftlint --fix` to auto-correct violations
2. **During development**: Build project to see warnings in Xcode
3. **Before PR**: Ensure no SwiftLint errors
4. **CI/CD**: Run SwiftLint in continuous integration pipeline
