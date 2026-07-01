//
//  TaskCalendarView.swift
//  StreakCalendar (App target)
//
//  Per-task KPIs + a month grid with color-coded completed days.
//

import SwiftUI

struct TaskCalendarView: View {
    @EnvironmentObject var store: StreakStore
    var taskID: UUID

    @State private var monthAnchor = Date()

    private var task: HabitTask? { store.tasks.first { $0.id == taskID } }
    private var engine: StreakEngine { StreakEngine(weekStartsMonday: store.settings.weekStartsMonday) }

    var body: some View {
        if let task {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    kpis(for: task)
                    monthHeader
                    MonthGrid(
                        task: task,
                        monthAnchor: monthAnchor,
                        weekStartsMonday: store.settings.weekStartsMonday
                    ) { day in
                        withAnimation(.snappy) { store.toggle(task, on: day) }
                    }
                    legend(for: task)
                }
                .padding(24)
                .frame(maxWidth: 720, alignment: .leading)
                .frame(maxWidth: .infinity)
            }
            .navigationTitle(task.name)
            .background(Color(nsColor: .windowBackgroundColor))
        } else {
            Text("Task not found").foregroundStyle(.secondary)
        }
    }

    private func kpis(for task: HabitTask) -> some View {
        let current = engine.currentStreak(task)
        let longest = engine.longestStreak(task)
        let rate = engine.completionRate(task, windowDays: store.settings.completionWindowDays)
        return LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 12)], spacing: 12) {
            KPICard(title: "Current Streak", value: "\(current)",
                    unit: task.targetType.streakUnit, icon: "flame.fill", tint: task.color)
            KPICard(title: "Longest", value: "\(longest)",
                    unit: task.targetType.streakUnit, icon: "trophy.fill", tint: Color(hex: KPIColor.best))
            KPICard(title: "Completion", value: "\(Int((rate * 100).rounded()))%",
                    unit: "last \(store.settings.completionWindowDays)d",
                    icon: "chart.line.uptrend.xyaxis", tint: Color(hex: KPIColor.rate))
        }
    }

    private var monthHeader: some View {
        HStack {
            Text(monthAnchor.formatted(.dateTime.month(.wide).year()))
                .font(.title3).bold()
            Spacer()
            Button { shiftMonth(-1) } label: { Image(systemName: "chevron.left") }
            Button("Today") { withAnimation { monthAnchor = Date() } }
            Button { shiftMonth(1) } label: { Image(systemName: "chevron.right") }
        }
    }

    private func shiftMonth(_ delta: Int) {
        if let d = Calendar.current.date(byAdding: .month, value: delta, to: monthAnchor) {
            withAnimation { monthAnchor = d }
        }
    }

    private func legend(for task: HabitTask) -> some View {
        HStack(spacing: 18) {
            HStack(spacing: 6) {
                RoundedRectangle(cornerRadius: 4).fill(task.color).frame(width: 14, height: 14)
                Text("Completed").font(.caption).foregroundStyle(.secondary)
            }
            HStack(spacing: 6) {
                RoundedRectangle(cornerRadius: 4)
                    .stroke(task.color, lineWidth: 2).frame(width: 14, height: 14)
                Text("Today").font(.caption).foregroundStyle(.secondary)
            }
            if task.targetType == .weekly {
                Text("Target: \(task.weeklyTarget)×/week")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
    }
}

/// A month laid out as a 7-column grid with tappable day cells.
struct MonthGrid: View {
    var task: HabitTask
    var monthAnchor: Date
    var weekStartsMonday: Bool
    var onTap: (Date) -> Void

    private var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.firstWeekday = weekStartsMonday ? 2 : 1
        return c
    }

    private var weekdaySymbols: [String] {
        let base = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
        let offset = weekStartsMonday ? 1 : 0
        return (0..<7).map { base[($0 + offset) % 7] }
    }

    var body: some View {
        let cal = calendar
        let comps = cal.dateComponents([.year, .month], from: monthAnchor)
        let firstOfMonth = cal.date(from: comps) ?? monthAnchor
        let dayRange = cal.range(of: .day, in: .month, for: firstOfMonth) ?? (1..<29)
        let firstWeekday = cal.component(.weekday, from: firstOfMonth)
        let leadingBlanks = (firstWeekday - cal.firstWeekday + 7) % 7
        let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 7)

        VStack(spacing: 10) {
            HStack {
                ForEach(weekdaySymbols, id: \.self) { symbol in
                    Text(symbol).font(.caption2).foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                }
            }
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(0..<leadingBlanks, id: \.self) { _ in
                    Color.clear.frame(height: 42)
                }
                ForEach(dayRange, id: \.self) { dayNumber in
                    if let date = cal.date(byAdding: .day, value: dayNumber - 1, to: firstOfMonth) {
                        DayCell(date: date, task: task) { onTap(date) }
                    }
                }
            }
        }
    }
}

/// One day: filled in the task color when completed, outlined when today.
struct DayCell: View {
    var date: Date
    var task: HabitTask
    var onTap: () -> Void

    var body: some View {
        let done = task.completedDates.contains(DateKey.key(date))
        let isToday = Calendar.current.isDateInToday(date)
        let isFuture = date > Date()
        let dayNumber = Calendar.current.component(.day, from: date)

        Button(action: onTap) {
            Text("\(dayNumber)")
                .font(.system(.callout, design: .rounded))
                .fontWeight(done ? .bold : .regular)
                .foregroundStyle(done ? .white : (isFuture ? Color.secondary.opacity(0.4) : Color.primary))
                .frame(maxWidth: .infinity)
                .frame(height: 42)
                .background(
                    RoundedRectangle(cornerRadius: 9)
                        .fill(done ? task.color : Color.secondary.opacity(0.08))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 9)
                        .stroke(isToday ? task.color : .clear, lineWidth: 2)
                )
        }
        .buttonStyle(.plain)
        .disabled(isFuture)
    }
}
