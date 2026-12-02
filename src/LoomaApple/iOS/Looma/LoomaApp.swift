//
//  LoomaApp.swift
//  Looma
//
//  Created by NESNILNEHC on 2025/10/29.
//

import SwiftUI
import SwiftData

@main
struct LoomaApp: App {
    // Initialize ModelContainer with iCloud support
    let modelContainer: ModelContainer = {
        let schema = Schema([ReflectionEntry.self])
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false,
            cloudKitDatabase: .automatic // Enable iCloud sync
        )

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            #if os(macOS)
            MacMainFlowView()
            #else
            RootTabView()
            #endif
        }
        .modelContainer(modelContainer)
#if os(macOS)
        .defaultSize(width: 900, height: 1000)
#endif
    }
}
