//
//  Models.swift
//  StreakCalendar (Shared between app + widget)
//
//  Core data types. Kept dependency-free and Codable so the same
//  structs power the app UI and the WidgetKit timeline.
//

import Foundation
import SwiftUI

/// How a task's target (and therefore its streak) is measured.
enum TargetType: String, Codable, CaseIterable, Identifiable {
    case daily          // must be done every day
    case weekly         // must be done N times within a week

    var id: String { rawValue }

    var label: String {
        switch self {
        case .daily:  return "Daily"
        case .weekly: return "Weekly target"
        }
    }

    /// Short unit for streak values in the UI ("days" vs "wks").
    var streakUnit: String { self == .daily ? "days" : "wks" }
}

/// A single tracked habit / task.
struct HabitTask: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var name: String
    var icon: String = "flame.fill"        // SF Symbol name
    var colorHex: String = "#FF7A45"
    var targetType: TargetType = .daily
    var weeklyTarget: Int = 5              // used when targetType == .weekly
    var createdAt: Date = Date()
    /// Completed day keys in "yyyy-MM-dd" form (stable, timezone-local).
    var completedDates: Set<String> = []
    var isArchived: Bool = false

    var color: Color { Color(hex: colorHex) }
}

/// App-wide preferences (persisted alongside tasks).
struct AppSettings: Codable, Equatable {
    var accentHex: String = "#FF7A45"
    var weekStartsMonday: Bool = true
    var themeMode: ThemeMode = .system
    var completionWindowDays: Int = 30     // window for completion-rate KPI
}

enum ThemeMode: String, Codable, CaseIterable, Identifiable {
    case system, light, dark

    var id: String { rawValue }
    var label: String { rawValue.capitalized }

    /// nil = follow the system appearance.
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light:  return .light
        case .dark:   return .dark
        }
    }
}

/// The full on-disk document (tasks + settings).
struct StreakData: Codable {
    var tasks: [HabitTask] = []
    var settings: AppSettings = AppSettings()

    // Custom decoding so older/partial files still load with sensible defaults.
    enum CodingKeys: String, CodingKey { case tasks, settings }

    init(tasks: [HabitTask] = [], settings: AppSettings = AppSettings()) {
        self.tasks = tasks
        self.settings = settings
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.tasks = (try? c.decode([HabitTask].self, forKey: .tasks)) ?? []
        self.settings = (try? c.decode(AppSettings.self, forKey: .settings)) ?? AppSettings()
    }
}
