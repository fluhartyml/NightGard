//
//  NightGardApp.swift
//  NightGard
//
//  Sysop Console Application
//

import SwiftUI
import SwiftData

@main
struct NightGardApp: App {
    let sharedModelContainer: ModelContainer
    
    init() {
        let schema = Schema([
            User.self
        ])
        
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false
        )

        do {
            sharedModelContainer = try ModelContainer(
                for: schema,
                configurations: [modelConfiguration]
            )
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}
