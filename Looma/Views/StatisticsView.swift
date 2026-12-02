//
//  StatisticsView.swift
//  Looma
//
//  Created by NESNILNEHC on 2025/10/30.
//

import SwiftUI
import SwiftData
import Charts

struct StatisticsView: View {
    let entries: [ReflectionEntry]

    private var moodDistribution: [MoodData] {
        var distribution: [String: Int] = [:]
        for entry in entries {
            if let mood = entry.mood {
                distribution[mood.displayName, default: 0] += 1
            }
        }
        return distribution.map { MoodData(mood: $0.key, count: $0.value) }
            .sorted { $0.count > $1.count }
    }

    private var weeklyIntensity: [IntensityData] {
        let calendar = Calendar.current
        let today = Date()
        let sevenDaysAgo = calendar.date(byAdding: .day, value: -7, to: today)!

        let recentEntries = entries.filter { $0.createdAt >= sevenDaysAgo }

        var dailyData: [Date: [Int]] = [:]
        for entry in recentEntries {
            let day = calendar.startOfDay(for: entry.createdAt)
            if let intensity = entry.intensity {
                dailyData[day, default: []].append(intensity)
            }
        }

        return dailyData.map { date, intensities in
            let avg = Double(intensities.reduce(0, +)) / Double(intensities.count)
            return IntensityData(date: date, average: avg)
        }.sorted { $0.date < $1.date }
    }

    private var averageIntensity: Double {
        let intensities = entries.compactMap { $0.intensity }
        guard !intensities.isEmpty else { return 0 }
        return Double(intensities.reduce(0, +)) / Double(intensities.count)
    }

    private var totalReflections: Int {
        entries.count
    }

    private var currentStreak: Int {
        calculateStreak()
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    Text("Your Journey")
                        .font(.system(.largeTitle, design: .rounded, weight: .bold))
                    Text("Insights from your reflections")
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 24)
                .padding(.top, 24)

                // Quick Stats
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 16) {
                    StatCard(
                        title: "Total Entries",
                        value: "\(totalReflections)",
                        icon: "doc.text.fill",
                        color: .blue
                    )

                    StatCard(
                        title: "Avg Intensity",
                        value: String(format: "%.1f", averageIntensity),
                        icon: "chart.line.uptrend.xyaxis",
                        color: .orange
                    )

                    StatCard(
                        title: "Current Streak",
                        value: "\(currentStreak) days",
                        icon: "flame.fill",
                        color: .red
                    )
                }
                .padding(.horizontal, 24)

                // Mood Distribution Chart
                if !moodDistribution.isEmpty {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Image(systemName: "chart.pie.fill")
                                .foregroundColor(.accentColor)
                            Text("Mood Distribution")
                                .font(.system(.headline, design: .rounded, weight: .semibold))
                        }

                        Chart(moodDistribution) { item in
                            BarMark(
                                x: .value("Mood", item.mood),
                                y: .value("Count", item.count)
                            )
                            .foregroundStyle(colorForMood(item.mood))
                            .cornerRadius(8)
                        }
                        .frame(height: 200)
                        .chartXAxis {
                            AxisMarks { value in
                                AxisValueLabel {
                                    if let mood = value.as(String.self) {
                                        Text(mood)
                                            .font(.caption)
                                            .lineLimit(1)
                                            .minimumScaleFactor(0.5)
                                    }
                                }
                            }
                        }
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.secondarySystemBackground)
                    )
                    .padding(.horizontal, 24)
                }

                // Weekly Intensity Trend
                if !weeklyIntensity.isEmpty {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Image(systemName: "chart.xyaxis.line")
                                .foregroundColor(.accentColor)
                            Text("7-Day Intensity Trend")
                                .font(.system(.headline, design: .rounded, weight: .semibold))
                        }

                        Chart(weeklyIntensity) { item in
                            LineMark(
                                x: .value("Date", item.date),
                                y: .value("Intensity", item.average)
                            )
                            .foregroundStyle(.blue)
                            .lineStyle(StrokeStyle(lineWidth: 3))

                            AreaMark(
                                x: .value("Date", item.date),
                                y: .value("Intensity", item.average)
                            )
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.blue.opacity(0.3), .blue.opacity(0.05)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                        }
                        .frame(height: 200)
                        .chartYScale(domain: 0...10)
                        .chartXAxis {
                            AxisMarks(values: .stride(by: .day)) { _ in
                                AxisValueLabel(format: .dateTime.month().day())
                            }
                        }
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.secondarySystemBackground)
                    )
                    .padding(.horizontal, 24)
                }

                // Most Common Moods
                if !moodDistribution.isEmpty {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Image(systemName: "star.fill")
                                .foregroundColor(.accentColor)
                            Text("Top Moods")
                                .font(.system(.headline, design: .rounded, weight: .semibold))
                        }

                        VStack(spacing: 12) {
                            ForEach(Array(moodDistribution.prefix(5).enumerated()), id: \.element.mood) { index, item in
                                HStack {
                                    Text("\(index + 1)")
                                        .font(.system(.caption, design: .rounded, weight: .bold))
                                        .foregroundColor(.secondary)
                                        .frame(width: 24)

                                    Text(emojiForMood(item.mood))
                                        .font(.title3)

                                    Text(item.mood)
                                        .font(.system(.body, design: .rounded))

                                    Spacer()

                                    Text("\(item.count)")
                                        .font(.system(.body, design: .rounded, weight: .semibold))
                                        .foregroundColor(.accentColor)

                                    Text("times")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                .padding(.vertical, 8)
                                .padding(.horizontal, 12)
                                .background(
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(colorForMood(item.mood).opacity(0.1))
                                )
                            }
                        }
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.secondarySystemBackground)
                    )
                    .padding(.horizontal, 24)
                }

                Spacer(minLength: 40)
            }
        }
        .background(Color.systemBackground)
    }

    private func calculateStreak() -> Int {
        let calendar = Calendar.current
        let sortedDates = entries.map { calendar.startOfDay(for: $0.createdAt) }
            .sorted(by: >)
            .reduce(into: [Date]()) { result, date in
                if !result.contains(date) {
                    result.append(date)
                }
            }

        guard !sortedDates.isEmpty else { return 0 }

        let today = calendar.startOfDay(for: Date())
        var streak = 0

        for date in sortedDates {
            let expectedDate = calendar.date(byAdding: .day, value: -streak, to: today)!
            if date == expectedDate {
                streak += 1
            } else {
                break
            }
        }

        return streak
    }

    private func colorForMood(_ moodName: String) -> Color {
        MoodType.allCases.first { $0.displayName == moodName }?.color ?? .gray
    }

    private func emojiForMood(_ moodName: String) -> String {
        MoodType.allCases.first { $0.displayName == moodName }?.emoji ?? "😐"
    }
}

struct MoodData: Identifiable {
    let id = UUID()
    let mood: String
    let count: Int
}

struct IntensityData: Identifiable {
    let id = UUID()
    let date: Date
    let average: Double
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)

            VStack(spacing: 4) {
                Text(value)
                    .font(.system(.title2, design: .rounded, weight: .bold))
                    .foregroundColor(.primary)

                Text(title)
                    .font(.system(.caption, design: .rounded))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.secondarySystemBackground)
        )
    }
}

// Cross-platform color helpers
extension Color {
    static var secondarySystemBackground: Color {
        #if os(macOS)
        return Color(NSColor.controlBackgroundColor)
        #else
        return Color(UIColor.secondarySystemBackground)
        #endif
    }

    static var systemBackground: Color {
        #if os(macOS)
        return Color(NSColor.windowBackgroundColor)
        #else
        return Color(UIColor.systemBackground)
        #endif
    }
}

#Preview {
    let sampleEntries = [
        ReflectionEntry(content: "Feeling great today!", moodType: "joyful", intensity: 8),
        ReflectionEntry(content: "A bit stressed", moodType: "stressed", intensity: 6),
        ReflectionEntry(content: "Very calm", moodType: "calm", intensity: 9),
        ReflectionEntry(content: "Grateful for everything", moodType: "grateful", intensity: 10),
        ReflectionEntry(content: "Anxious about tomorrow", moodType: "anxious", intensity: 5)
    ]
    StatisticsView(entries: sampleEntries)
}
