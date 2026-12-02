//
//  LoomaWidget.swift
//  Looma
//
//  Created by NESNILNEHC on 2025/10/30.
//

import WidgetKit
import SwiftUI
import SwiftData

// Widget for displaying latest reflection and mood
struct LoomaWidget: Widget {
    let kind: String = "LoomaWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: ReflectionProvider()) { entry in
            LoomaWidgetEntryView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Looma Reflection")
        .description("View your latest reflection and mood")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

// Timeline Provider
struct ReflectionProvider: TimelineProvider {
    func placeholder(in context: Context) -> WidgetReflectionEntry {
        WidgetReflectionEntry(
            date: Date(),
            reflection: "Take a moment to reflect on your day...",
            mood: .calm,
            intensity: 7
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (WidgetReflectionEntry) -> Void) {
        let entry = WidgetReflectionEntry(
            date: Date(),
            reflection: "Feeling grateful for the little things today",
            mood: .grateful,
            intensity: 8
        )
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<WidgetReflectionEntry>) -> Void) {
        Task {
            let entry = await fetchLatestReflection()
            let timeline = Timeline(entries: [entry], policy: .atEnd)
            completion(timeline)
        }
    }

    private func fetchLatestReflection() async -> WidgetReflectionEntry {
        // In a real implementation, fetch from SwiftData
        // For now, return a placeholder
        return WidgetReflectionEntry(
            date: Date(),
            reflection: "Your latest reflection will appear here",
            mood: .neutral,
            intensity: 5
        )
    }
}

// Timeline Entry
struct WidgetReflectionEntry: TimelineEntry {
    let date: Date
    let reflection: String
    let mood: MoodType?
    let intensity: Int?

    init(date: Date, reflection: String, mood: MoodType?, intensity: Int?) {
        self.date = date
        self.reflection = reflection
        self.mood = mood
        self.intensity = intensity
    }
}

// Widget Views
struct LoomaWidgetEntryView: View {
    var entry: ReflectionProvider.Entry
    @Environment(\.widgetFamily) var family

    var body: some View {
        switch family {
        case .systemSmall:
            SmallWidgetView(entry: entry)
        case .systemMedium:
            MediumWidgetView(entry: entry)
        case .systemLarge:
            LargeWidgetView(entry: entry)
        default:
            SmallWidgetView(entry: entry)
        }
    }
}

struct SmallWidgetView: View {
    let entry: WidgetReflectionEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "heart.text.square.fill")
                    .foregroundStyle(.pink.gradient)
                Spacer()
                if let mood = entry.mood {
                    Text(mood.emoji)
                        .font(.title2)
                }
            }

            Text("Latest Reflection")
                .font(.caption2)
                .foregroundColor(.secondary)
                .textCase(.uppercase)

            if let mood = entry.mood {
                Text(mood.displayName)
                    .font(.system(.body, design: .rounded, weight: .semibold))
                    .foregroundStyle(mood.color.gradient)
            }

            Spacer()
        }
        .padding()
    }
}

struct MediumWidgetView: View {
    let entry: WidgetReflectionEntry

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "heart.text.square.fill")
                        .foregroundStyle(.pink.gradient)
                    Text("Latest")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .textCase(.uppercase)
                }

                if let mood = entry.mood {
                    HStack(spacing: 6) {
                        Text(mood.emoji)
                            .font(.title)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(mood.displayName)
                                .font(.system(.body, design: .rounded, weight: .semibold))
                            if let intensity = entry.intensity {
                                Text("Intensity: \(intensity)/10")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }

                Spacer()

                Text(entry.reflection)
                    .font(.caption)
                    .lineLimit(2)
                    .foregroundColor(.secondary)
            }

            Spacer()
        }
        .padding()
    }
}

struct LargeWidgetView: View {
    let entry: WidgetReflectionEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "heart.text.square.fill")
                    .font(.title2)
                    .foregroundStyle(.pink.gradient)
                Text("Your Reflection")
                    .font(.system(.headline, design: .rounded, weight: .semibold))
                Spacer()
                Text(entry.date, style: .time)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            if let mood = entry.mood {
                HStack(spacing: 12) {
                    Text(mood.emoji)
                        .font(.system(size: 48))

                    VStack(alignment: .leading, spacing: 4) {
                        Text(mood.displayName)
                            .font(.system(.title3, design: .rounded, weight: .bold))
                            .foregroundStyle(mood.color.gradient)

                        if let intensity = entry.intensity {
                            HStack(spacing: 4) {
                                ForEach(0..<10) { index in
                                    Circle()
                                        .fill(index < intensity ? mood.color : Color.gray.opacity(0.3))
                                        .frame(width: 8, height: 8)
                                }
                            }
                        }
                    }
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(mood.color.opacity(0.1))
                )
            }

            Text(entry.reflection)
                .font(.system(.body, design: .rounded))
                .lineLimit(4)
                .foregroundColor(.primary)

            Spacer()
        }
        .padding()
    }
}

#Preview("Small", as: .systemSmall) {
    LoomaWidget()
} timeline: {
    WidgetReflectionEntry(
        date: Date(),
        reflection: "Feeling peaceful and content",
        mood: .peaceful,
        intensity: 8
    )
}

#Preview("Medium", as: .systemMedium) {
    LoomaWidget()
} timeline: {
    WidgetReflectionEntry(
        date: Date(),
        reflection: "Today was challenging but I learned a lot",
        mood: .grateful,
        intensity: 7
    )
}

#Preview("Large", as: .systemLarge) {
    LoomaWidget()
} timeline: {
    WidgetReflectionEntry(
        date: Date(),
        reflection: "Had a wonderful day connecting with friends and family. Feeling grateful for all the support.",
        mood: .joyful,
        intensity: 9
    )
}
