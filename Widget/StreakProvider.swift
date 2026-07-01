//
//  StreakProvider.swift
//  StreakWidgetExtension
//
//  Reads the shared StreakData and schedules refreshes hourly and at midnight.
//

import WidgetKit
import SwiftUI

struct StreakEntry: TimelineEntry {
    let date: Date
    let tasks: [HabitTask]
    let settings: AppSettings
}

struct StreakProvider: TimelineProvider {
    func placeholder(in context: Context) -> StreakEntry {
        StreakEntry(date: Date(), tasks: StreakStore.sampleTasks(), settings: AppSettings())
    }

    func getSnapshot(in context: Context, completion: @escaping (StreakEntry) -> Void) {
        completion(currentEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<StreakEntry>) -> Void) {
        let entry = currentEntry()
        let cal = Calendar.current
        let nextHour = cal.date(byAdding: .hour, value: 1, to: Date()) ?? Date().addingTimeInterval(3600)
        let nextMidnight = cal.nextDate(after: Date(),
                                        matching: DateComponents(hour: 0, minute: 1),
                                        matchingPolicy: .nextTime) ?? nextHour
        let refresh = min(nextHour, nextMidnight)
        completion(Timeline(entries: [entry], policy: .after(refresh)))
    }

    private func currentEntry() -> StreakEntry {
        let data = StreakStore.loadForWidget()
        return StreakEntry(date: Date(),
                           tasks: data.tasks.filter { !$0.isArchived },
                           settings: data.settings)
    }
}
