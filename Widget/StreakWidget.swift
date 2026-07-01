//
//  StreakWidget.swift
//  StreakWidgetExtension
//
//  Desktop widget: KPI indexes on top + per-task streak lines.
//  Supports small / medium / large families.
//

import WidgetKit
import SwiftUI

struct StreakOverviewWidget: Widget {
    let kind = "StreakOverviewWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: StreakProvider()) { entry in
            StreakWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Streak Overview")
        .description("KPI indexes on top with your task streaks.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

struct StreakWidgetView: View {
    var entry: StreakEntry
    @Environment(\.widgetFamily) private var family

    private var engine: StreakEngine { StreakEngine(weekStartsMonday: entry.settings.weekStartsMonday) }

    var body: some View {
        switch family {
        case .systemSmall: smallView
        case .systemLarge: largeView
        default:           mediumView
        }
    }

    // MARK: - KPI header (the "indexes on top")

    private var kpiHeader: some View {
        let current = engine.aggregateCurrentStreak(entry.tasks)
        let longest = engine.aggregateLongestStreak(entry.tasks)
        let rate = engine.aggregateCompletionRate(entry.tasks, windowDays: entry.settings.completionWindowDays)
        return HStack(spacing: 8) {
            KPIChip(icon: "flame.fill", value: "\(current)", label: "streak", tint: Color(hex: KPIColor.streak))
            KPIChip(icon: "trophy.fill", value: "\(longest)", label: "best", tint: Color(hex: KPIColor.best))
            KPIChip(icon: "chart.line.uptrend.xyaxis", value: "\(Int((rate * 100).rounded()))%", label: "rate", tint: Color(hex: KPIColor.rate))
        }
    }

    // MARK: - Small

    private var smallView: some View {
        let current = engine.aggregateCurrentStreak(entry.tasks)
        return VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 5) {
                Image(systemName: "flame.fill").foregroundStyle(Color(hex: KPIColor.streak))
                Text("Streak").font(.caption).bold()
                Spacer()
            }
            Text("\(current)")
                .font(.system(size: 44, weight: .bold, design: .rounded))
            Text("day\(current == 1 ? "" : "s") in a row")
                .font(.caption2).foregroundStyle(.secondary)
            Spacer(minLength: 0)
            if let top = topTask {
                MiniTaskLine(task: top, engine: engine)
            }
        }
    }

    // MARK: - Medium

    private var mediumView: some View {
        VStack(alignment: .leading, spacing: 8) {
            kpiHeader
            Divider()
            if entry.tasks.isEmpty {
                emptyLine
            } else {
                VStack(spacing: 6) {
                    ForEach(entry.tasks.prefix(3)) { task in
                        MiniTaskLine(task: task, engine: engine)
                    }
                }
            }
            Spacer(minLength: 0)
        }
    }

    // MARK: - Large

    private var largeView: some View {
        VStack(alignment: .leading, spacing: 10) {
            kpiHeader
            Divider()
            if entry.tasks.isEmpty {
                emptyLine
            } else {
                VStack(spacing: 9) {
                    ForEach(entry.tasks.prefix(6)) { task in
                        MiniTaskLine(task: task, engine: engine, showWeek: true)
                    }
                }
            }
            Spacer(minLength: 0)
            Text("Updated \(entry.date.formatted(date: .omitted, time: .shortened))")
                .font(.system(size: 9)).foregroundStyle(.tertiary)
        }
    }

    private var emptyLine: some View {
        Text("Open Streak Calendar to add a task.")
            .font(.caption).foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var topTask: HabitTask? {
        entry.tasks.max { engine.currentStreak($0) < engine.currentStreak($1) }
    }
}

// MARK: - Pieces

struct KPIChip: View {
    var icon: String
    var value: String
    var label: String
    var tint: Color

    var body: some View {
        VStack(spacing: 2) {
            Image(systemName: icon).font(.caption).foregroundStyle(tint)
            Text(value).font(.system(.headline, design: .rounded)).bold()
            Text(label).font(.system(size: 9)).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 6)
        .background(RoundedRectangle(cornerRadius: 10).fill(tint.opacity(0.14)))
    }
}

struct MiniTaskLine: View {
    var task: HabitTask
    var engine: StreakEngine
    var showWeek: Bool = false

    var body: some View {
        let current = engine.currentStreak(task)
        HStack(spacing: 8) {
            Image(systemName: task.icon).foregroundStyle(task.color).frame(width: 18)
            Text(task.name).font(.caption).lineLimit(1)
            Spacer(minLength: 4)
            if showWeek { WeekDots(task: task) }
            HStack(spacing: 3) {
                Image(systemName: "flame.fill").font(.system(size: 9))
                Text("\(current)").font(.caption2.bold())
            }
            .foregroundStyle(task.color)
        }
    }
}

struct WeekDots: View {
    var task: HabitTask
    var body: some View {
        let cal = Calendar.current
        let days: [Date] = (0..<7).reversed().compactMap {
            cal.date(byAdding: .day, value: -$0, to: Date())
        }
        HStack(spacing: 3) {
            ForEach(days, id: \.self) { day in
                Circle()
                    .fill(task.completedDates.contains(DateKey.key(day)) ? task.color
                                                                         : Color.secondary.opacity(0.22))
                    .frame(width: 7, height: 7)
            }
        }
    }
}
