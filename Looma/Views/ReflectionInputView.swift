//
//  ReflectionInputView.swift
//  Looma
//
//  Created by NESNILNEHC on 2025/10/29.
//

import SwiftUI
import SwiftData
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

struct ReflectionInputView: View {
    @Binding var text: String
    @ObservedObject var store: ReflectionStore
    var previousText: String? = nil
    @FocusState private var isFocused: Bool

    @State private var saveTask: Task<Void, Never>?
    @State private var saveStatus: SaveStatus = .idle
    @State private var isManualSaving = false

    // Mood tracking states
    @State private var selectedMood: MoodType?
    @State private var intensity: Int?

    private var systemBackgroundColor: Color {
        #if os(macOS)
        return Color(NSColor.controlBackgroundColor)
        #else
        return Color(UIColor.systemBackground)
        #endif
    }

    private var hasContent: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    enum SaveStatus {
        case idle
        case saving
        case saved
        case error

        var message: String {
            switch self {
            case .idle:
                return ""
            case .saving:
                return "Saving..."
            case .saved:
                return "Saved"
            case .error:
                return "Save failed"
            }
        }

        var icon: String {
            switch self {
            case .idle:
                return ""
            case .saving:
                return "circle.dashed"
            case .saved:
                return "checkmark.circle.fill"
            case .error:
                return "exclamationmark.circle.fill"
            }
        }
    }

    // Single-mode input (history and preview controls removed)

    var body: some View {
        ZStack {
            // Refined background gradient
            LinearGradient(
                colors: [
                    Color(red: 0.99, green: 0.99, blue: 0.995),
                    Color(red: 0.97, green: 0.975, blue: 0.98)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                // Enhanced header section
                VStack(spacing: 16) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 10) {
                                // Decorative icon
                                Image(systemName: "heart.text.square.fill")
                                    .font(.title3)
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [Color.accentColor, Color.accentColor.opacity(0.7)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )

                                Text("How are you feeling?")
                                    .font(.system(.title, design: .rounded, weight: .bold))
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [Color.primary, Color.primary.opacity(0.8)],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                            }

                            Text("Take a moment to reflect on your thoughts and feelings")
                                .font(.system(.subheadline, design: .rounded))
                                .foregroundColor(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        Spacer()
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 24)
                    .padding(.bottom, 8)

                    // Mode switch removed for simplified flow

                    // Save status indicator
                    if saveStatus != .idle {
                        HStack(spacing: 8) {
                            Image(systemName: saveStatus.icon)
                                .font(.caption)
                                .foregroundColor(saveStatusColor)
                            Text(saveStatus.message)
                                .font(.system(.caption, design: .rounded, weight: .medium))
                                .foregroundColor(saveStatusColor)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(
                            Capsule()
                                .fill(saveStatusColor.opacity(0.1))
                        )
                        .padding(.horizontal, 24)
                        .transition(.opacity.combined(with: .move(edge: .top)))
                    }
                }

                // Mood Picker
                MoodPickerView(selectedMood: $selectedMood, intensity: $intensity)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 8)

                // Enhanced text input area
                ScrollView {
                    VStack(spacing: 0) {
                        ZStack(alignment: .topLeading) {
                            if text.isEmpty {
                                VStack {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 8) {
                                            Text("Write your thoughts here...")
                                                .foregroundColor(.secondary.opacity(0.5))
                                                .font(.system(.body, design: .rounded))
                                            Text("✨ This is your safe space to express yourself")
                                                .foregroundColor(.secondary.opacity(0.4))
                                                .font(.system(.caption, design: .rounded))
                                        }
                                        .padding(.horizontal, 24)
                                        .padding(.vertical, 24)
                                        Spacer()
                                    }
                                    Spacer()
                                }
                                .allowsHitTesting(false)
                            }
                            TextEditor(text: $text)
                                .scrollContentBackground(.hidden)
                                .font(.system(.body, design: .rounded))
                                .foregroundColor(.primary)
                                .lineSpacing(8)
                                .kerning(0.3)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 20)
                                .focused($isFocused)
                                .onChange(of: text) {
                                    if !isManualSaving { triggerAutoSave() }
                                }
                        }
                        .frame(minHeight: 350, maxHeight: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 24)
                                .fill(systemBackgroundColor)
                                .shadow(
                                    color: isFocused ? Color.accentColor.opacity(0.2) : Color.black.opacity(0.06),
                                    radius: isFocused ? 16 : 10,
                                    x: 0,
                                    y: isFocused ? 6 : 3
                                )
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 24)
                                .stroke(
                                    isFocused ?
                                        LinearGradient(
                                            colors: [Color.accentColor.opacity(0.6), Color.accentColor.opacity(0.3)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ) :
                                        LinearGradient(
                                            colors: [Color.gray.opacity(0.15), Color.gray.opacity(0.08)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ),
                                    lineWidth: isFocused ? 2.5 : 1
                                )
                        )
                        .padding(.horizontal, 24)
                        .padding(.top, 16)
                        .padding(.bottom, 20)
                        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isFocused)
                    }
                }

                // Confirmation button section
                VStack(spacing: 12) {
                    Button(action: {
                        confirmSave()
                    }) {
                        HStack(spacing: 12) {
                            if saveStatus == .saving || isManualSaving {
                                ProgressView()
                                    .scaleEffect(0.9)
                                    .tint(.white)
                            } else {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 20, weight: .semibold))
                            }

                            Text(saveStatus == .saved ? "Saved ✓" : "Confirm & Save")
                                .font(.system(.headline, design: .rounded, weight: .semibold))
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .foregroundColor(.white)
                        .background(
                            Group {
                                if hasContent {
                                    LinearGradient(
                                        colors: [Color.accentColor, Color.accentColor.opacity(0.8)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                } else {
                                    LinearGradient(
                                        colors: [Color.gray.opacity(0.3), Color.gray.opacity(0.25)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                }
                            }
                        )
                        .cornerRadius(16)
                        .shadow(
                            color: hasContent ? Color.accentColor.opacity(0.3) : Color.clear,
                            radius: hasContent ? 12 : 0,
                            x: 0,
                            y: hasContent ? 6 : 0
                        )
                    }
                    .disabled(!hasContent || saveStatus == .saving || isManualSaving)
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: hasContent)
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: saveStatus)

                    Text("Auto-saves as you type")
                        .font(.system(.caption2, design: .rounded))
                        .foregroundColor(.secondary.opacity(0.7))
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
                .padding(.top, 8)
                .background(
                    LinearGradient(
                        colors: [
                            Color.clear,
                            Color(red: 0.99, green: 0.99, blue: 0.995).opacity(0.95)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            }
        }
        .onAppear {
            // Auto-focus on appear
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                isFocused = true
            }
        }
        // History sheet removed
    }

    private var saveStatusColor: Color {
        switch saveStatus {
        case .idle:
            return .clear
        case .saving:
            return .blue
        case .saved:
            return .green
        case .error:
            return .red
        }
    }

    private func confirmSave() {
        guard hasContent else { return }

        isManualSaving = true
        saveTask?.cancel()

        Task {
            await save()
            isManualSaving = false
        }
    }

    private func triggerAutoSave() {
        // Cancel previous save task
        saveTask?.cancel()

        // Reset status to idle if we had a saved state
        if saveStatus == .saved {
            withAnimation(.easeInOut(duration: 0.2)) {
                saveStatus = .idle
            }
        }

        // Create new save task with delay
        saveTask = Task {
            do {
                try await Task.sleep(for: .seconds(2))

                if !Task.isCancelled {
                    await save()
                }
            } catch {
                // Task was cancelled, ignore
            }
        }
    }

    private func save() async {
        guard hasContent else {
            return
        }

        withAnimation(.easeInOut(duration: 0.2)) {
            saveStatus = .saving
        }

        do {
            try await store.save(
                text,
                moodType: selectedMood?.rawValue,
                intensity: intensity
            )

            if !Task.isCancelled {
                withAnimation(.easeInOut(duration: 0.3)) {
                    saveStatus = .saved
                }

                // Clear saved status after 3 seconds
                Task {
                    try? await Task.sleep(for: .seconds(3))
                    if !Task.isCancelled {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            saveStatus = .idle
                        }
                    }
                }
            }
        } catch {
            print("Failed to save: \(error)")
            withAnimation(.easeInOut(duration: 0.2)) {
                saveStatus = .error
            }
        }
    }
}

// History helpers and sheet removed in simplified flow

#Preview {
    let modelContainer = try! ModelContainer(for: ReflectionEntry.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    let modelContext = modelContainer.mainContext
    let store = ReflectionStore(modelContext: modelContext)

    return ReflectionInputView(
        text: .constant(""),
        store: store
    )
}
