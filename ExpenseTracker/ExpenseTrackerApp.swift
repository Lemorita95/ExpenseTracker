//
//  ExpenseTrackerApp.swift
//  ExpenseTracker
//
//  Created by Leandro Morita on 25/07/26.
//

import SwiftUI
import SwiftData

@main
struct ExpenseTrackerApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Expense.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            TabView {
                ContentView()
                    .tabItem {
                        Label("Expenses", systemImage: "list.bullet")
                    }
                SummaryView()
                    .tabItem {
                        Label("Summary", systemImage: "chart.pie.fill")
                    }
            }
        }
        .modelContainer(sharedModelContainer)
    }
}
