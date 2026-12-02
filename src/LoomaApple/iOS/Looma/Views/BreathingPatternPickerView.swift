//
//  BreathingPatternPickerView.swift
//  Looma
//
//  Created by NESNILNEHC on 2025/10/30.
//

import SwiftUI

struct BreathingPatternPickerView: View {
    @Binding var selectedPattern: BreathingPattern
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    ForEach(BreathingPattern.allCases) { pattern in
                        PatternCard(
                            pattern: pattern,
                            isSelected: selectedPattern == pattern
                        ) {
                            selectedPattern = pattern
                            dismiss()
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Choose Your Rhythm")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct PatternCard: View {
    let pattern: BreathingPattern
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 12) {
                    Image(systemName: pattern.icon)
                        .font(.title2)
                        .foregroundColor(pattern.color)
                        .frame(width: 40, height: 40)
                        .background(
                            Circle()
                                .fill(pattern.color.opacity(0.15))
                        )

                    VStack(alignment: .leading, spacing: 4) {
                        Text(pattern.displayName)
                            .font(.system(.headline, design: .rounded, weight: .semibold))
                            .foregroundColor(.primary)

                        Text(pattern.description)
                            .font(.system(.caption, design: .rounded))
                            .foregroundColor(.secondary)
                            .lineLimit(2)
                    }

                    Spacer()

                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(pattern.color)
                            .font(.title3)
                    }
                }

                Divider()

                HStack(spacing: 20) {
                    TimingLabel(
                        icon: "arrow.up.circle.fill",
                        label: "Inhale",
                        value: pattern.inhale
                    )

                    if pattern.hold > 0 {
                        TimingLabel(
                            icon: "pause.circle.fill",
                            label: "Hold",
                            value: pattern.hold
                        )
                    }

                    TimingLabel(
                        icon: "arrow.down.circle.fill",
                        label: "Exhale",
                        value: pattern.exhale
                    )

                    if pattern.holdAfterExhale > 0 {
                        TimingLabel(
                            icon: "pause.circle.fill",
                            label: "Hold",
                            value: pattern.holdAfterExhale
                        )
                    }
                }
                .font(.caption)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(systemBackground)
                    .shadow(
                        color: isSelected ? pattern.color.opacity(0.3) : Color.black.opacity(0.05),
                        radius: isSelected ? 12 : 6,
                        x: 0,
                        y: isSelected ? 4 : 2
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        isSelected ? pattern.color : Color.clear,
                        lineWidth: isSelected ? 2 : 0
                    )
            )
        }
        .buttonStyle(.plain)
    }

    private var systemBackground: Color {
        #if os(macOS)
        Color(NSColor.controlBackgroundColor)
        #else
        Color(UIColor.secondarySystemBackground)
        #endif
    }
}

struct TimingLabel: View {
    let icon: String
    let label: String
    let value: Double

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(.accentColor)

            Text("\(Int(value))s")
                .font(.system(.caption2, design: .rounded, weight: .semibold))

            Text(label)
                .font(.system(.caption2, design: .rounded))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    BreathingPatternPickerView(selectedPattern: .constant(.defaultPattern))
}
