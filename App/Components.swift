//
//  Components.swift
//  StreakCalendar (App target)
//
//  Reusable KPI card, task row card, and the 7-day strip.
//

import SwiftUI

/// A single KPI tile used on the dashboard and task pages.
struct KPICard: View {
    var title: String
    var value: String
    var unit: String
    var icon: String
    var tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: icon).foregroundStyle(tint)
                Text(title).font(.caption).foregroundStyle(.secondary)
                Spacer(minLength: 0)
            }
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(value)
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .contentTransition(.numericText())
                Text(unit).font(.caption).foregroundStyle(.secondary)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color(nsColor: .controlBackgroundColor)))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(tint.opacity(0.20), lineWidth: 1))
    }
}

/// Dashboard row for a task: icon, name, streak, week strip and a done toggle.
struct TaskRowCard: View {
    @EnvironmentObject var store: StreakStore
    var task: HabitTask
    var onOpen: () -> Void
    var onEdit: () -> Void

    private var engine: StreakEngine { StreakEngine(weekStartsMonday: store.settings.weekStartsMonday) }

    var body: some View {
        let current = engine.currentStreak(task)
        let doneToday = engine.isCompleted(task, on: Date())

        HStack(spacing: 14) {
            ZStack {
                Circle().fill(task.color.opacity(0.18)).frame(width: 44, height: 44)
                Image(systemName: task.icon).foregroundStyle(task.color)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(task.name).font(.headline)
                HStack(spacing: 10) {
                    Label("\(current)", systemImage: "flame.fill")
                        .font(.caption).foregroundStyle(.secondary)
                    Text(task.targetType == .daily ? "Daily" : "\(task.weeklyTarget)×/week")
                        .font(.caption).foregroundStyle(.secondary)
                }
                WeekStrip(task: task)
            }

            Spacer()

            Button {
                withAnimation(.snappy) { store.toggle(task, on: Date()) }
            } label: {
                Image(systemName: doneToday ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 28))
                    .foregroundStyle(doneToday ? task.color : Color.secondary.opacity(0.45))
            }
            .buttonStyle(.plain)
            .help(doneToday ? "Mark today as not done" : "Mark today as done")
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color(nsColor: .controlBackgroundColor)))
        .contentShape(Rectangle())
        .onTapGesture(count: 2) { onOpen() }
        .contextMenu {
            Button("Open Calendar") { onOpen() }
            Button("Edit…") { onEdit() }
            Divider()
            Button("Delete", role: .destructive) { store.delete(task) }
        }
    }
}

/// Last 7 days as small bars, filled in the task color when completed.
struct WeekStrip: View {
    var task: HabitTask
    var body: some View {
        let cal = Calendar.current
        let days: [Date] = (0..<7).reversed().compactMap {
            cal.date(byAdding: .day, value: -$0, to: Date())
        }
        HStack(spacing: 4) {
            ForEach(days, id: \.self) { day in
                let done = task.completedDates.contains(DateKey.key(day))
                RoundedRectangle(cornerRadius: 3)
                    .fill(done ? task.color : Color.secondary.opacity(0.15))
                    .frame(width: 18, height: 6)
            }
        }
    }
}
