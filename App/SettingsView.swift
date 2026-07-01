//
//  SettingsView.swift
//  StreakCalendar (App target)
//
//  Preferences: appearance, calendar behavior, data, and about.
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var store: StreakStore

    private var themeBinding: Binding<ThemeMode> {
        Binding(get: { store.settings.themeMode }, set: { store.settings.themeMode = $0 })
    }
    private var weekBinding: Binding<Bool> {
        Binding(get: { store.settings.weekStartsMonday }, set: { store.settings.weekStartsMonday = $0 })
    }
    private var windowBinding: Binding<Int> {
        Binding(get: { store.settings.completionWindowDays }, set: { store.settings.completionWindowDays = $0 })
    }

    var body: some View {
        Form {
            Section("Appearance") {
                Picker("Theme", selection: themeBinding) {
                    ForEach(ThemeMode.allCases) { Text($0.label).tag($0) }
                }
                .pickerStyle(.segmented)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Accent color")
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6), spacing: 10) {
                        ForEach(Palette.options, id: \.self) { hex in
                            Circle()
                                .fill(Color(hex: hex))
                                .frame(width: 26, height: 26)
                                .overlay(Circle().stroke(Color.primary,
                                                         lineWidth: store.settings.accentHex == hex ? 2.5 : 0))
                                .contentShape(Circle())
                                .onTapGesture { store.settings.accentHex = hex }
                        }
                    }
                }
            }

            Section("Calendar") {
                Toggle("Week starts on Monday", isOn: weekBinding)
                Picker("Completion window", selection: windowBinding) {
                    Text("7 days").tag(7)
                    Text("30 days").tag(30)
                    Text("90 days").tag(90)
                    Text("365 days").tag(365)
                }
            }

            Section("Data") {
                LabeledContent("Tasks", value: "\(store.tasks.count)")
                Button("Reload from disk") { store.reload() }
                Text("Tasks and settings are stored in your App Group container so the widget can read them.")
                    .font(.caption).foregroundStyle(.secondary)
            }

            Section("About") {
                LabeledContent("App", value: "Streak Calendar")
                LabeledContent("Version", value: "1.0")
                Text("Track daily and weekly habit streaks with color-coded calendars and a desktop widget.")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .navigationTitle("Settings")
    }
}
