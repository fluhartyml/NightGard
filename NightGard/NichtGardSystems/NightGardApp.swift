//
//  NightGardApp.swift
//  NightGard
//
//  Main application entry point with window configuration
//

import SwiftUI
import SwiftData

@main
struct NightGardApp: App {
    
    init() {
        let schema = Schema([
            Message.self,
            FileArea.self,
            NightGardFile.self,
            NightGardBulletin.self,
            NightGardMenu.self,
            NightGardMenuItem.self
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
    
    var sharedModelContainer: ModelContainer
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
        .defaultSize(width: 320, height: 240)
        .windowResizability(.contentSize)
        .commands {
            CommandGroup(replacing: .newItem) { }
        }
    }
}
