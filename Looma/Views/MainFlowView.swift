//
//  MainFlowView.swift
//  Looma
//
//  Created by NESNILNEHC on 2025/10/29.
//

import SwiftUI
import SwiftData
#if os(macOS)
import AppKit
import UniformTypeIdentifiers
#endif

struct MainFlowView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var store: ReflectionStore

    @State private var showAnimation = true
    @State private var latestEntry: ReflectionEntry?
    @State private var currentText: String = ""
    @State private var isLoading = true

    init() {
        // Create a temporary store that will be updated in onAppear
        let tempContext = ModelContext(try! ModelContainer(for: ReflectionEntry.self))
        _store = StateObject(wrappedValue: ReflectionStore(modelContext: tempContext))
    }

    var body: some View {
        Group {
            if showAnimation {
                BreathingRingView(
                    previousText: latestEntry?.content,
                    onComplete: {
                        // Animation completed, load latest entry and show input
                        Task {
                            await loadLatestEntry()
                            showAnimation = false
                        }
                    }
                )
            } else {
                if isLoading {
                    ProgressView()
                        .task {
                            await loadLatestEntry()
                        }
                } else {
                    ReflectionInputView(text: $currentText, store: store, previousText: latestEntry?.content)
                        .transition(.opacity)
                }
            }
        }
        .onAppear {
            // Always begin with the breathing animation on launch.
            // We still load the latest entry to display as context on the animation view and prefill input later.
            store.modelContext = modelContext
            Task {
                await loadLatestEntry()
                // Do not flip showAnimation here; let BreathingRingView's onComplete control the transition.
            }
        }
    }

    private func loadLatestEntry() async {
        isLoading = true

        let entry = await store.loadLatest()

        await MainActor.run {
            latestEntry = entry

            // Always start with blank input to encourage a fresh reflection
            currentText = ""

            isLoading = false
        }
    }
}

#Preview {
    MainFlowView()
        .modelContainer(for: ReflectionEntry.self)
}

#if os(macOS)
// MARK: - macOS Split View with History Sidebar
struct MacMainFlowView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var store: ReflectionStore

    @State private var history: [ReflectionEntry] = []
    @State private var isLoadingHistory = true
    @State private var selectedEntry: ReflectionEntry?
    @State private var searchText: String = ""

    @State private var showAnimation = true
    @State private var latestEntry: ReflectionEntry?
    @State private var currentText: String = ""

    init() {
        let temp = ModelContext(try! ModelContainer(for: ReflectionEntry.self))
        _store = StateObject(wrappedValue: ReflectionStore(modelContext: temp))
    }

    var body: some View {
        NavigationSplitView {
            sidebar
                .navigationTitle("History")
                .toolbar { macToolbar }
        }
        detail: {
            detail
        }
        .navigationSplitViewColumnWidth(min: 220, ideal: 280, max: 340)
        .onAppear {
            store.modelContext = modelContext
            Task {
                await loadLatest()
                await loadHistory()
            }
        }
    }

    private var sidebar: some View {
        Group {
            if isLoadingHistory {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if filteredHistory.isEmpty {
                ContentUnavailableView("No Results", systemImage: "magnifyingglass", description: Text("Try a different search."))
            } else {
                List(selection: $selectedEntry) {
                    if !todaySection.isEmpty {
                        Section("Today") {
                            ForEach(todaySection) { entry in
                                historyRow(entry)
                            }
                        }
                    }
                    if !yesterdaySection.isEmpty {
                        Section("Yesterday") {
                            ForEach(yesterdaySection) { entry in
                                historyRow(entry)
                            }
                        }
                    }
                    if !earlierSection.isEmpty {
                        Section("Earlier") {
                            ForEach(earlierSection) { entry in
                                historyRow(entry)
                            }
                        }
                    }
                }
                .listStyle(.sidebar)
                .searchable(text: $searchText, placement: .sidebar)
            }
        }
    }

    private var detail: some View {
        Group {
            if showAnimation {
                BreathingRingView(previousText: latestEntry?.content) {
                    Task { showAnimation = false }
                }
            } else {
                ReflectionInputView(text: $currentText, store: store, previousText: selectedEntry?.content ?? latestEntry?.content)
            }
        }
    }

    @ToolbarContentBuilder
    private var macToolbar: some ToolbarContent {
        ToolbarItemGroup(placement: .automatic) {
            Button(action: { showAnimation = true }) { Label("Focus", systemImage: "circle.dashed") }
                .keyboardShortcut("r", modifiers: .command)
                .help("Start breathing focus (⌘R)")
            Button(action: { currentText = "" }) { Label("New", systemImage: "plus") }
                .keyboardShortcut("n", modifiers: .command)
                .help("New reflection (⌘N)")
            Button(action: { Task { try? await store.save(currentText) } }) { Label("Save", systemImage: "checkmark.circle") }
                .keyboardShortcut("s", modifiers: .command)
                .help("Save (⌘S)")
            ExportButton(entries: history)
                .help("Export reflections")
            Button(action: { searchText = ""; selectedEntry = nil }) { Label("Clear", systemImage: "xmark.circle") }
                .help("Clear search and selection")
        }
    }

    private func loadLatest() async {
        let entry = await store.loadLatest()
        await MainActor.run {
            latestEntry = entry
            currentText = ""
        }
    }

    private func loadHistory() async {
        do {
            let list = try await store.getAll()
            await MainActor.run {
                history = list
                isLoadingHistory = false
            }
        } catch {
            await MainActor.run { isLoadingHistory = false }
        }
    }

    // MARK: - History helpers
    private var filteredHistory: [ReflectionEntry] {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return history }
        return history.filter { $0.content.lowercased().contains(q) }
    }

    private var todaySection: [ReflectionEntry] { section(for: .today) }
    private var yesterdaySection: [ReflectionEntry] { section(for: .yesterday) }
    private var earlierSection: [ReflectionEntry] { section(for: .earlier) }

    private enum DayBucket { case today, yesterday, earlier }
    private func section(for bucket: DayBucket) -> [ReflectionEntry] {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        return filteredHistory.filter { entry in
            let d = cal.startOfDay(for: entry.createdAt)
            switch bucket {
            case .today: return cal.isDate(d, inSameDayAs: today)
            case .yesterday:
                if let y = cal.date(byAdding: .day, value: -1, to: today) { return cal.isDate(d, inSameDayAs: y) }
                return false
            case .earlier:
                if let y = cal.date(byAdding: .day, value: -1, to: today) { return d < y }
                return false
            }
        }
    }

    @ViewBuilder
    private func historyRow(_ entry: ReflectionEntry) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Circle().fill(Color.accentColor.opacity(0.25)).frame(width: 6, height: 6)
                Text(entry.createdAt, style: .time)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Text(entry.content)
                .lineLimit(2)
        }
        .tag(entry)
    }
}
#endif

#if os(macOS)
// MARK: - Export Button (macOS)
private struct ExportButton: View {
    let entries: [ReflectionEntry]

    var body: some View {
        Button {
            export()
        } label: {
            Label("Export", systemImage: "square.and.arrow.up")
        }
    }

    private func export() {
        let panel = NSSavePanel()
        panel.title = "Export Reflections"
        panel.allowedContentTypes = [.plainText]
        panel.nameFieldStringValue = "Reflections.txt"
        if panel.runModal() == .OK, let url = panel.url {
            let df = DateFormatter()
            df.dateStyle = .medium
            df.timeStyle = .short
            let text = entries.map { entry in
                "\(df.string(from: entry.createdAt))\n\n\(entry.content)"
            }.joined(separator: "\n\n———\n\n")
            do {
                try text.write(to: url, atomically: true, encoding: .utf8)
            } catch {
                // Silent fail; in a real app consider surfacing an error HUD
            }
        }
    }
}
#endif
