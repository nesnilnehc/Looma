//
//  BreathingRingView.swift
//  Looma
//
//  Created by NESNILNEHC on 2025/10/29.
//

import SwiftUI
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

struct BreathingRingView: View {
    @State private var scale: CGFloat = 1.0
    @State private var opacity: Double = 0.8
    var previousText: String?
    var onComplete: () -> Void

    // Breathing pattern support
    @State private var selectedPattern: BreathingPattern = .defaultPattern
    @State private var showingPatternPicker = false

    // Initial calm display duration (seconds) before animating
    private let initialDisplayDuration: Double = 5.0

    @State private var hasStarted = false
    @State private var showingAnimation = false
    @State private var currentPhase: BreathingPhase = .inhale
    @State private var currentCycle = 0

    private var systemBackgroundColor: Color {
        #if os(macOS)
        return Color(NSColor.controlBackgroundColor)
        #else
        return Color(UIColor.systemBackground)
        #endif
    }

    private var currentDateString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMMM d"
        formatter.locale = Locale.current
        return formatter.string(from: Date())
    }

    private var currentTimeString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        formatter.locale = Locale.current
        return formatter.string(from: Date())
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            // Subtle background gradient
            LinearGradient(
                colors: [
                    Color(red: 0.98, green: 0.98, blue: 0.99),
                    Color(red: 0.96, green: 0.97, blue: 0.98)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            // Top controls
            HStack {
                Button(action: {
                    showingPatternPicker = true
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: selectedPattern.icon)
                        Text(selectedPattern.displayName)
                            .font(.system(.caption, design: .rounded, weight: .semibold))
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(selectedPattern.color.opacity(0.15))
                    )
                }
                .tint(selectedPattern.color)

                Spacer()

                Button(action: {
                    DispatchQueue.main.async { onComplete() }
                }) {
                    Text("Skip")
                        .font(.system(.subheadline, design: .rounded, weight: .semibold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(
                            Capsule()
                                .fill(Color.black.opacity(0.05))
                        )
                }
                .tint(.secondary)
            }
            .padding(.top, 12)
            .padding(.horizontal, 16)

            VStack(spacing: 36) {
                // Date display at the top
                VStack(spacing: 8) {
                    Text(currentDateString)
                        .font(.system(.title2, design: .rounded, weight: .semibold))
                        .foregroundColor(.primary.opacity(0.8))

                    Text(currentTimeString)
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundColor(.secondary.opacity(0.7))
                }
                .padding(.top, 24)

                // Breathing rings (centered and responsive)
                GeometryReader { proxy in
                    let minSide = min(proxy.size.width, proxy.size.height)
                    let outerGlow = minSide * 0.7
                    let mainRing = minSide * 0.45
                    let innerRing = minSide * 0.325
                    ZStack {
                    // Outer glow effect with pulsing
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [
                                        Color.accentColor.opacity(0.20),
                                        Color.accentColor.opacity(0.08),
                                        Color.clear
                                    ],
                                    center: .center,
                                    startRadius: outerGlow * 0.2,
                                    endRadius: outerGlow * 0.5
                                )
                            )
                            .frame(width: outerGlow, height: outerGlow)
                            .scaleEffect(scale)

                    // Main ring with improved gradient
                        Circle()
                            .stroke(
                                AngularGradient(
                                    colors: [
                                        Color.accentColor.opacity(0.95),
                                        Color.accentColor.opacity(0.7),
                                        Color.accentColor.opacity(0.5),
                                        Color.accentColor.opacity(0.7),
                                        Color.accentColor.opacity(0.95)
                                    ],
                                    center: .center,
                                    angle: .degrees(showingAnimation ? 360 : 0)
                                ),
                                style: StrokeStyle(lineWidth: 8, lineCap: .round)
                            )
                            .frame(width: mainRing, height: mainRing)
                            .scaleEffect(scale)
                            .opacity(opacity)

                    // Inner ring with dash pattern
                        Circle()
                            .stroke(
                                Color.accentColor.opacity(0.5),
                                style: StrokeStyle(lineWidth: 4, lineCap: .round, dash: [10, 5])
                            )
                            .frame(width: innerRing, height: innerRing)
                            .scaleEffect(scale * 0.72)
                            .opacity(opacity * 0.8)

                    // Center dot with glow
                        Circle()
                            .fill(Color.accentColor.opacity(0.9))
                            .frame(width: 12, height: 12)
                            .scaleEffect(scale * 0.25)
                            .blur(radius: showingAnimation ? 2 : 0)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                }
                .frame(maxHeight: 360)
                .shadow(color: Color.accentColor.opacity(0.25), radius: 30, x: 0, y: 10)

                // Previous reflection display with improved design
                if let previousText = previousText, !previousText.isEmpty {
                    VStack(spacing: 16) {
                        HStack(spacing: 8) {
                            Circle()
                                .fill(Color.accentColor.opacity(0.3))
                                .frame(width: 6, height: 6)
                            Text("Last Reflection")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .textCase(.uppercase)
                                .tracking(1.5)
                            Circle()
                                .fill(Color.accentColor.opacity(0.3))
                                .frame(width: 6, height: 6)
                        }

                        Text(previousText)
                            .font(.system(.body, design: .rounded))
                            .foregroundColor(.primary.opacity(0.85))
                            .multilineTextAlignment(.center)
                            .lineLimit(4)
                            .padding(.horizontal, 24)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(systemBackgroundColor)
                                    .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 4)
                            )
                    }
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                }

                Spacer(minLength: 16)
            }
        }
        .sheet(isPresented: $showingPatternPicker) {
            BreathingPatternPickerView(selectedPattern: $selectedPattern)
        }
        .onAppear {
            if !hasStarted {
                hasStarted = true
                startSequence()
            }
        }
    }

    enum BreathingPhase {
        case inhale, hold, exhale, holdAfterExhale
    }

    private func startSequence() {
        // First, display static for 5 seconds
        Task {
            try? await Task.sleep(for: .seconds(initialDisplayDuration))

            // Then start breathing animation
            showingAnimation = true
            startBreathingCycle()
        }
    }

    private func startBreathingCycle() {
        Task {
            for cycle in 0..<selectedPattern.recommendedCycles {
                currentCycle = cycle + 1

                // Inhale
                currentPhase = .inhale
                withAnimation(.easeInOut(duration: selectedPattern.inhale)) {
                    scale = 1.18
                    opacity = 1.0
                }
                try? await Task.sleep(for: .seconds(selectedPattern.inhale))

                // Hold (if applicable)
                if selectedPattern.hold > 0 {
                    currentPhase = .hold
                    try? await Task.sleep(for: .seconds(selectedPattern.hold))
                }

                // Exhale
                currentPhase = .exhale
                withAnimation(.easeInOut(duration: selectedPattern.exhale)) {
                    scale = 1.0
                    opacity = 0.8
                }
                try? await Task.sleep(for: .seconds(selectedPattern.exhale))

                // Hold after exhale (if applicable)
                if selectedPattern.holdAfterExhale > 0 {
                    currentPhase = .holdAfterExhale
                    try? await Task.sleep(for: .seconds(selectedPattern.holdAfterExhale))
                }
            }

            // Complete all cycles
            onComplete()
        }
    }
}

#Preview {
    BreathingRingView(
        previousText: "Yesterday I felt grateful for the sunny weather and the time I spent reading a good book.",
        onComplete: {
            print("Animation completed")
        }
    )
}
