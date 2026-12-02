//
//  MoodPickerView.swift
//  Looma
//
//  Created by NESNILNEHC on 2025/10/30.
//

import SwiftUI

struct MoodPickerView: View {
    @Binding var selectedMood: MoodType?
    @Binding var intensity: Int?

    var body: some View {
        VStack(spacing: 20) {
            // Mood selection
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) {
                    Image(systemName: "face.smiling")
                        .font(.subheadline)
                        .foregroundColor(.accentColor)
                    Text("How are you feeling?")
                        .font(.system(.subheadline, design: .rounded, weight: .semibold))
                        .foregroundColor(.secondary)
                }

                // Mood grid
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible()),
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 12) {
                    ForEach(MoodType.allCases) { mood in
                        MoodButton(
                            mood: mood,
                            isSelected: selectedMood == mood,
                            action: {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    selectedMood = mood
                                    // Set default intensity if not set
                                    if intensity == nil {
                                        intensity = 5
                                    }
                                }
                            }
                        )
                    }
                }
            }

            // Intensity slider (only shown when mood is selected)
            if selectedMood != nil, let currentIntensity = intensity {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 8) {
                        Image(systemName: "slider.horizontal.3")
                            .font(.subheadline)
                            .foregroundColor(.accentColor)
                        Text("Intensity: \(currentIntensity)/10")
                            .font(.system(.subheadline, design: .rounded, weight: .semibold))
                            .foregroundColor(.secondary)
                    }

                    HStack(spacing: 12) {
                        Text("Low")
                            .font(.caption)
                            .foregroundColor(.secondary)

                        Slider(
                            value: Binding(
                                get: { Double(currentIntensity) },
                                set: { intensity = Int($0) }
                            ),
                            in: 1...10,
                            step: 1
                        )
                        .tint(selectedMood?.color ?? .accentColor)

                        Text("High")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(secondarySystemBackground)
        )
    }

    private var secondarySystemBackground: Color {
        #if os(macOS)
        return Color(NSColor.controlBackgroundColor)
        #else
        return Color(UIColor.secondarySystemBackground)
        #endif
    }
}

struct MoodButton: View {
    let mood: MoodType
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Text(mood.emoji)
                    .font(.system(size: 28))

                Text(mood.displayName)
                    .font(.system(.caption2, design: .rounded, weight: .medium))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 70)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? mood.color.opacity(0.2) : tertiarySystemBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        isSelected ? mood.color : Color.clear,
                        lineWidth: isSelected ? 2 : 0
                    )
            )
            .shadow(
                color: isSelected ? mood.color.opacity(0.3) : Color.clear,
                radius: isSelected ? 8 : 0,
                x: 0,
                y: isSelected ? 4 : 0
            )
        }
        .buttonStyle(.plain)
    }

    private var tertiarySystemBackground: Color {
        #if os(macOS)
        return Color(NSColor.tertiarySystemFill)
        #else
        return Color(UIColor.tertiarySystemBackground)
        #endif
    }
}

#Preview {
    VStack {
        MoodPickerView(
            selectedMood: .constant(.joyful),
            intensity: .constant(7)
        )
        .padding()

        MoodPickerView(
            selectedMood: .constant(nil),
            intensity: .constant(nil)
        )
        .padding()
    }
}
