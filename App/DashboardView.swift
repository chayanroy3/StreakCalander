//
//  DashboardView.swift
//  StreakCalendar (App target)
//
//  KPI indexes on top + a card per task with today's toggle and a week strip.
//

import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var store: StreakStore

    var onOpenTask: (UUID) -> Void
    var onNew: () -> Void
    var onEdit: (HabitTask) -> Void

    private var engine: StreakEngine { StreakEngine(weekStartsMonday: store.settings.weekStartsMonday) }
    private var tasks: [HabitTask] { store.tasks.filter { !$0.isArchived } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                header
                kpiRow

                if tasks.isEmpty {
                    emptyState
                } else {
                    VStack(spacing: 10) {
                        ForEach(tasks) { task in
                            TaskRowCard(
                                task: task,
                                onOpen: { onOpenTask(task.id) },
                                onEdit: { onEdit(task) }
                            )
                        }
                    }
                }
            }
            .padding(24)
            .frame(maxWidth: 820, alignment: .leading)
            .frame(maxWidth: .infinity)
        }
        .navigationTitle("Dashboard")
        .background(Color(nsColor: .windowBackgroundColor))
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(Date().formatted(.dateTime.weekday(.wide).month().day()))
                    .font(.title2).bold()
                Text("Keep your streaks alive.")
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button(action: onNew) {
                Label("New Task", systemImage: "plus")
            }
            .buttonStyle(.borderedProminent)
        }
    }

    private var kpiRow: some View {
        let current = engine.aggregateCurrentStreak(tasks)
        let longest = engine.aggregateLongestStreak(tasks)
        let rate = engine.aggregateCompletionRate(tasks, windowDays: store.settings.completionWindowDays)
        let progress = engine.todayProgress(tasks)

        return LazyVGrid(columns: [GridItem(.adaptive(minimum: 165), spacing: 12)], spacing: 12) {
            KPICard(title: "Current Streak",
                    value: "\(current)",
                    unit: current == 1 ? "day" : "days",
                    icon: "flame.fill",
                    tint: Color(hex: KPIColor.streak))
            KPICard(title: "Longest Streak",
                    value: "\(longest)",
                    unit: longest == 1 ? "day" : "days",
                    icon: "trophy.fill",
                    tint: Color(hex: KPIColor.best))
            KPICard(title: "Completion",
                    value: "\(Int((rate * 100).rounded()))%",
                    unit: "last \(store.settings.completionWindowDays)d",
                    icon: "chart.line.uptrend.xyaxis",
                    tint: Color(hex: KPIColor.rate))
            KPICard(title: "Today",
                    value: "\(progress.done)/\(progress.due)",
                    unit: "done",
                    icon: "checkmark.circle.fill",
                    tint: Color(hex: KPIColor.today))
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "calendar.badge.plus")
                .font(.system(size: 44))
                .foregroundStyle(.secondary)
            Text("No tasks yet").font(.headline)
            Text("Create your first task to start a streak.")
                .foregroundStyle(.secondary)
            Button(action: onNew) { Text("Add Task") }
                .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 48)
    }
}
