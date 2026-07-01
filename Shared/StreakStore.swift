//
//  StreakStore.swift
//  StreakCalendar (Shared)
//
//  Loads/saves the StreakData document to the App Group container so the
//  app and the widget read the same file. Falls back to Application Support
//  if the App Group is unavailable (app still works; widget won't see data).
//

import Foundation
import SwiftUI
import Combine
#if canImport(WidgetKit)
import WidgetKit
#endif

final class StreakStore: ObservableObject {

    /// Must match the App Group ID configured on BOTH targets' entitlements.
    static let appGroup = "group.com.chayanalytics.StreakCalendar"
    static let fileName = "streaks.json"

    static let shared = StreakStore()

    @Published var data: StreakData {
        didSet { save() }
    }

    // Convenience accessors ------------------------------------------------
    var tasks: [HabitTask] {
        get { data.tasks }
        set { data.tasks = newValue }
    }
    var settings: AppSettings {
        get { data.settings }
        set { data.settings = newValue }
    }

    // MARK: - Init

    private init() {
        if let loaded = Self.load() {
            self.data = loaded
        } else {
            // First run: seed sample tasks so the app + widget aren't empty.
            self.data = StreakData(tasks: Self.sampleTasks())
            save()
        }
    }

    // MARK: - File location (App Group first, then Application Support)

    static func dataFileURL() -> URL? {
        let fm = FileManager.default
        if let group = fm.containerURL(forSecurityApplicationGroupIdentifier: appGroup) {
            return group.appendingPathComponent(fileName)
        }
        if let appSupport = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first {
            let dir = appSupport.appendingPathComponent("StreakCalendar", isDirectory: true)
            try? fm.createDirectory(at: dir, withIntermediateDirectories: true)
            return dir.appendingPathComponent(fileName)
        }
        return nil
    }

    // MARK: - Load / Save

    static func load() -> StreakData? {
        guard let url = dataFileURL(),
              let raw = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(StreakData.self, from: raw)
    }

    /// Load without instantiating the observable singleton (used by the widget).
    static func loadForWidget() -> StreakData {
        load() ?? StreakData(tasks: sampleTasks())
    }

    func save() {
        if let url = Self.dataFileURL() {
            do {
                let encoded = try JSONEncoder().encode(data)
                try encoded.write(to: url, options: .atomic)
            } catch {
                print("StreakStore save error: \(error)")
            }
        }
        #if canImport(WidgetKit)
        WidgetCenter.shared.reloadAllTimelines()
        #endif
    }

    func reload() {
        if let loaded = Self.load() { self.data = loaded }
    }

    // MARK: - Mutations

    func toggle(_ task: HabitTask, on date: Date) {
        guard let i = data.tasks.firstIndex(where: { $0.id == task.id }) else { return }
        let key = DateKey.key(date)
        if data.tasks[i].completedDates.contains(key) {
            data.tasks[i].completedDates.remove(key)
        } else {
            data.tasks[i].completedDates.insert(key)
        }
    }

    func add(_ task: HabitTask) { data.tasks.append(task) }

    func update(_ task: HabitTask) {
        if let i = data.tasks.firstIndex(where: { $0.id == task.id }) { data.tasks[i] = task }
    }

    func delete(_ task: HabitTask) {
        data.tasks.removeAll { $0.id == task.id }
    }

    // MARK: - Sample data

    static func sampleTasks() -> [HabitTask] {
        let cal = Calendar.current
        func keys(_ offsets: [Int]) -> Set<String> {
            Set(offsets.compactMap { cal.date(byAdding: .day, value: -$0, to: Date()) }.map { DateKey.key($0) })
        }
        var exercise = HabitTask(name: "Exercise", icon: "figure.run", colorHex: "#FF7A45", targetType: .daily)
        exercise.completedDates = keys([0, 1, 2, 3, 5, 6, 7, 8, 10, 11, 14])

        var read = HabitTask(name: "Read 20 min", icon: "book.fill", colorHex: "#4361EE", targetType: .daily)
        read.completedDates = keys([0, 1, 2, 4, 5, 6, 9])

        var gym = HabitTask(name: "Gym", icon: "dumbbell.fill", colorHex: "#06D6A0", targetType: .weekly, weeklyTarget: 4)
        gym.completedDates = keys([1, 3, 5, 8, 10, 12, 15, 17])

        return [exercise, read, gym]
    }
}
