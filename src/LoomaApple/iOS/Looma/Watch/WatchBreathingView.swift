//
//  WatchBreathingView.swift
//  Looma Watch App
//
//  Created by NESNILNEHC on 2025/10/30.
//

import SwiftUI

// Apple Watch 优化的呼吸视图
#if os(watchOS)
struct WatchBreathingView: View {
    @State private var scale: CGFloat = 1.0
    @State private var isAnimating = false
    @State private var currentPhase: String = "Breathe In"
    @State private var selectedPattern: BreathingPattern = .defaultPattern

    var body: some View {
        VStack(spacing: 16) {
            // Breathing circle
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            selectedPattern.color.opacity(0.8),
                            selectedPattern.color.opacity(0.4)
                        ],
                        center: .center,
                        startRadius: 10,
                        endRadius: 50
                    )
                )
                .frame(width: 80, height: 80)
                .scaleEffect(scale)
                .animation(.easeInOut(duration: 3), value: scale)

            // Phase text
            Text(currentPhase)
                .font(.caption)
                .foregroundColor(.secondary)

            // Control buttons
            HStack(spacing: 20) {
                Button {
                    if isAnimating {
                        stopBreathing()
                    } else {
                        startBreathing()
                    }
                } label: {
                    Image(systemName: isAnimating ? "pause.fill" : "play.fill")
                }
                .buttonStyle(.plain)
            }
        }
        .navigationTitle("Breathe")
    }

    private func startBreathing() {
        isAnimating = true
        breathingCycle()
    }

    private func stopBreathing() {
        isAnimating = false
        scale = 1.0
    }

    private func breathingCycle() {
        guard isAnimating else { return }

        Task {
            // Inhale
            currentPhase = "Breathe In"
            scale = 1.5
            try? await Task.sleep(for: .seconds(selectedPattern.inhale))

            guard isAnimating else { return }

            // Hold
            if selectedPattern.hold > 0 {
                currentPhase = "Hold"
                try? await Task.sleep(for: .seconds(selectedPattern.hold))
            }

            guard isAnimating else { return }

            // Exhale
            currentPhase = "Breathe Out"
            scale = 1.0
            try? await Task.sleep(for: .seconds(selectedPattern.exhale))

            // Repeat
            breathingCycle()
        }
    }
}

struct WatchQuickReflectionView: View {
    @State private var selectedMood: MoodType?
    @State private var intensity: Int = 5

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                Text("How are you feeling?")
                    .font(.headline)

                // Quick mood selector
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                    ForEach([MoodType.joyful, .calm, .anxious, .sad]) { mood in
                        Button {
                            selectedMood = mood
                        } label: {
                            VStack(spacing: 4) {
                                Text(mood.emoji)
                                    .font(.title2)
                                Text(mood.displayName)
                                    .font(.caption2)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(8)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(selectedMood == mood ? mood.color.opacity(0.3) : Color.gray.opacity(0.1))
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }

                if selectedMood != nil {
                    Button("Save") {
                        // Save reflection
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .padding()
        }
        .navigationTitle("Quick Check-In")
    }
}

#Preview {
    NavigationStack {
        WatchBreathingView()
    }
}
#endif
