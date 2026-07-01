//
//  StreakCalendarApp.swift
//  StreakCalendar (App target)
//

import SwiftUI

@main
struct StreakCalendarApp: App {
    @StateObject private var store = StreakStore.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .frame(minWidth: 920, minHeight: 620)
                .preferredColorScheme(store.settings.themeMode.colorScheme)
                .tint(Color(hex: store.settings.accentHex))
        }
        .windowStyle(.titleBar)
        .windowToolbarStyle(.unified)
        .commands {
            CommandGroup(replacing: .newItem) {}   // no "New Window"
        }

        // Preferences window (Cmd+,)
        Settings {
            SettingsView()
                .environmentObject(store)
                .preferredColorScheme(store.settings.themeMode.colorScheme)
                .tint(Color(hex: store.settings.accentHex))
                .frame(width: 480, height: 560)
        }
    }
}
