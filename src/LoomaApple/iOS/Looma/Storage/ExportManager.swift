//
//  ExportManager.swift
//  Looma
//
//  Created by NESNILNEHC on 2025/10/30.
//

import Foundation
import SwiftUI
import SwiftData
import UniformTypeIdentifiers

@MainActor
class ExportManager {
    enum ExportFormat {
        case json
        case text
        case csv
    }

    enum ExportError: LocalizedError {
        case noData
        case encodingFailed
        case fileCreationFailed

        var errorDescription: String? {
            switch self {
            case .noData:
                return "No data to export"
            case .encodingFailed:
                return "Failed to encode data"
            case .fileCreationFailed:
                return "Failed to create export file"
            }
        }
    }

    // MARK: - Export Functions

    static func exportData(_ entries: [ReflectionEntry], format: ExportFormat) throws -> URL {
        guard !entries.isEmpty else {
            throw ExportError.noData
        }

        let fileName = generateFileName(format: format)
        let fileURL = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)

        let content: String
        switch format {
        case .json:
            content = try exportAsJSON(entries)
        case .text:
            content = exportAsText(entries)
        case .csv:
            content = exportAsCSV(entries)
        }

        try content.write(to: fileURL, atomically: true, encoding: .utf8)
        return fileURL
    }

    // MARK: - Format-specific Export

    private static func exportAsJSON(_ entries: [ReflectionEntry]) throws -> String {
        let dateFormatter = ISO8601DateFormatter()

        let exportData: [[String: String]] = entries.map { entry in
            var dict: [String: String] = [:]
            dict["content"] = entry.content
            dict["createdAt"] = dateFormatter.string(from: entry.createdAt)
            dict["updatedAt"] = dateFormatter.string(from: entry.updatedAt)
            dict["mood"] = entry.mood?.displayName ?? ""
            dict["moodEmoji"] = entry.mood?.emoji ?? ""
            dict["intensity"] = entry.intensity?.description ?? ""
            dict["tags"] = entry.tags.joined(separator: ", ")
            return dict
        }

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]

        guard let jsonData = try? encoder.encode(exportData),
              let jsonString = String(data: jsonData, encoding: .utf8) else {
            throw ExportError.encodingFailed
        }

        return jsonString
    }

    private static func exportAsText(_ entries: [ReflectionEntry]) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .long
        dateFormatter.timeStyle = .short

        var text = "Looma Reflections Export\n"
        text += "Generated: \(dateFormatter.string(from: Date()))\n"
        text += "Total Entries: \(entries.count)\n"
        text += String(repeating: "=", count: 60) + "\n\n"

        for (index, entry) in entries.enumerated() {
            text += "Entry #\(index + 1)\n"
            text += "Date: \(dateFormatter.string(from: entry.createdAt))\n"

            if let mood = entry.mood {
                text += "Mood: \(mood.emoji) \(mood.displayName)"
                if let intensity = entry.intensity {
                    text += " (Intensity: \(intensity)/10)"
                }
                text += "\n"
            }

            if !entry.tags.isEmpty {
                text += "Tags: \(entry.tags.joined(separator: ", "))\n"
            }

            text += "\nContent:\n\(entry.content)\n"
            text += "\n" + String(repeating: "-", count: 60) + "\n\n"
        }

        return text
    }

    private static func exportAsCSV(_ entries: [ReflectionEntry]) -> String {
        let dateFormatter = ISO8601DateFormatter()

        var csv = "Date,Mood,Emoji,Intensity,Tags,Content\n"

        for entry in entries {
            let date = dateFormatter.string(from: entry.createdAt)
            let mood = entry.mood?.displayName ?? ""
            let emoji = entry.mood?.emoji ?? ""
            let intensity = entry.intensity?.description ?? ""
            let tags = entry.tags.joined(separator: "; ")
            let content = escapeCSV(entry.content)

            csv += "\(date),\(mood),\(emoji),\(intensity),\"\(tags)\",\"\(content)\"\n"
        }

        return csv
    }

    // MARK: - Helper Functions

    private static func generateFileName(format: ExportFormat) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd_HHmmss"
        let timestamp = dateFormatter.string(from: Date())

        let ext: String
        switch format {
        case .json: ext = "json"
        case .text: ext = "txt"
        case .csv: ext = "csv"
        }

        return "looma_export_\(timestamp).\(ext)"
    }

    private static func escapeCSV(_ string: String) -> String {
        string.replacingOccurrences(of: "\"", with: "\"\"")
    }

    // MARK: - Statistics

    static func generateStatistics(from entries: [ReflectionEntry]) -> [String: Any] {
        var stats: [String: Any] = [:]

        stats["totalEntries"] = entries.count

        // Mood distribution
        var moodCount: [String: Int] = [:]
        for entry in entries {
            if let mood = entry.mood {
                moodCount[mood.displayName, default: 0] += 1
            }
        }
        stats["moodDistribution"] = moodCount

        // Average intensity
        let intensities = entries.compactMap { $0.intensity }
        if !intensities.isEmpty {
            let avg = Double(intensities.reduce(0, +)) / Double(intensities.count)
            stats["averageIntensity"] = String(format: "%.1f", avg)
        }

        // Date range
        if let first = entries.last, let last = entries.first {
            stats["dateRange"] = [
                "from": first.createdAt,
                "to": last.createdAt
            ]
        }

        return stats
    }
}

// MARK: - SwiftUI Integration

struct ExportButton: View {
    let entries: [ReflectionEntry]
    @State private var showingExporter = false
    @State private var exportURL: URL?
    @State private var exportFormat: ExportManager.ExportFormat = .json
    @State private var showError = false
    @State private var errorMessage = ""

    var body: some View {
        Menu {
            Button {
                exportFormat = .json
                exportData()
            } label: {
                Label("Export as JSON", systemImage: "doc.text")
            }

            Button {
                exportFormat = .text
                exportData()
            } label: {
                Label("Export as Text", systemImage: "doc.plaintext")
            }

            Button {
                exportFormat = .csv
                exportData()
            } label: {
                Label("Export as CSV", systemImage: "tablecells")
            }
        } label: {
            Label("Export", systemImage: "square.and.arrow.up")
        }
        .fileExporter(
            isPresented: $showingExporter,
            document: ExportDocument(url: exportURL),
            contentType: contentType,
            defaultFilename: exportURL?.lastPathComponent
        ) { result in
            switch result {
            case .success:
                break
            case .failure(let error):
                errorMessage = error.localizedDescription
                showError = true
            }
        }
        .alert("Export Error", isPresented: $showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
    }

    private var contentType: UTType {
        switch exportFormat {
        case .json: return .json
        case .text: return .plainText
        case .csv: return .commaSeparatedText
        }
    }

    private func exportData() {
        do {
            let url = try ExportManager.exportData(entries, format: exportFormat)
            exportURL = url
            showingExporter = true
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }
}

// Document type for file exporter
struct ExportDocument: FileDocument {
    static var readableContentTypes: [UTType] = [.plainText, .json, .commaSeparatedText]

    let url: URL?

    init(url: URL?) {
        self.url = url
    }

    init(configuration: ReadConfiguration) throws {
        url = nil
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        guard let url = url,
              let data = try? Data(contentsOf: url) else {
            throw ExportManager.ExportError.fileCreationFailed
        }
        return FileWrapper(regularFileWithContents: data)
    }
}
