//
//  StreakEngine.swift
//  StreakCalendar (Shared)
//
//  Pure functions that turn a task's completion history into streaks,
//  completion rates and progress numbers. No UI, no persistence.
//

import Foundation

/// Stable "yyyy-MM-dd" keys for a day (timezone-local, Gregorian).
enum DateKey {
    static let formatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.calendar = Calendar(identifier: .gregorian)
        f.timeZone = .current
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()
    static func key(_ date: Date) -> String { formatter.string(from: date) }
    static func date(_ key: String) -> Date? { formatter.date(from: key) }
}

struct StreakEngine {
    let calendar: Calendar

    init(weekStartsMonday: Bool) {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = .current
        c.firstWeekday = weekStartsMonday ? 2 : 1   // 2 = Monday, 1 = Sunday
        self.calendar = c
    }

    func isCompleted(_ task: HabitTask, on date: Date) -> Bool {
        task.completedDates.contains(DateKey.key(date))
    }

    // MARK: - Daily

    /// Consecutive completed days ending today (or yesterday if today is not
    /// yet done, so an unfinished "today" never breaks an existing streak).
    func dailyCurrentStreak(_ task: HabitTask, asOf now: Date = Date()) -> Int {
        var day = calendar.startOfDay(for: now)
        if !task.completedDates.contains(DateKey.key(day)) {
            guard let y = calendar.date(byAdding: .day, value: -1, to: day) else { return 0 }
            day = y
        }
        var streak = 0
        while task.completedDates.contains(DateKey.key(day)) {
            streak += 1
            guard let prev = calendar.date(byAdding: .day, value: -1, to: day) else { break }
            day = prev
        }
        return streak
    }

    func dailyLongestStreak(_ task: HabitTask) -> Int {
        let days = task.completedDates
            .compactMap { DateKey.date($0) }
            .map { calendar.startOfDay(for: $0) }
            .sorted()
        guard !days.isEmpty else { return 0 }
        var longest = 1, run = 1
        for i in 1..<days.count {
            guard let prevExpected = calendar.date(byAdding: .day, value: -1, to: days[i]) else { continue }
            if calendar.isDate(prevExpected, inSameDayAs: days[i - 1]) {
                run += 1
            } else {
                run = 1
            }
            longest = max(longest, run)
        }
        return longest
    }

    // MARK: - Weekly

    func weekInterval(containing date: Date) -> DateInterval {
        calendar.dateInterval(of: .weekOfYear, for: date)
            ?? DateInterval(start: calendar.startOfDay(for: date), duration: 86_400)
    }

    func completions(in interval: DateInterval, task: HabitTask) -> Int {
        task.completedDates.reduce(0) { acc, key in
            guard let d = DateKey.date(key) else { return acc }
            return interval.contains(d) ? acc + 1 : acc
        }
    }

    /// Consecutive weeks that hit the weekly target. The in-progress current
    /// week only counts once its target is met, but never breaks the streak.
    func weeklyCurrentStreak(_ task: HabitTask, asOf now: Date = Date()) -> Int {
        var streak = 0
        let thisWeek = weekInterval(containing: now)
        if completions(in: thisWeek, task: task) >= task.weeklyTarget { streak += 1 }

        guard var cursor = calendar.date(byAdding: .weekOfYear, value: -1, to: thisWeek.start) else {
            return streak
        }
        while true {
            let interval = weekInterval(containing: cursor)
            if completions(in: interval, task: task) >= task.weeklyTarget {
                streak += 1
                guard let earlier = calendar.date(byAdding: .weekOfYear, value: -1, to: interval.start) else { break }
                cursor = earlier
            } else {
                break
            }
        }
        return streak
    }

    func weeklyLongestStreak(_ task: HabitTask) -> Int {
        let weekStarts = Set(task.completedDates
            .compactMap { DateKey.date($0) }
            .map { weekInterval(containing: $0).start })
        let metWeeks = weekStarts
            .filter { completions(in: weekInterval(containing: $0), task: task) >= task.weeklyTarget }
            .sorted()
        guard !metWeeks.isEmpty else { return 0 }
        var longest = 1, run = 1
        for i in 1..<metWeeks.count {
            if let nextExpected = calendar.date(byAdding: .weekOfYear, value: 1, to: metWeeks[i - 1]),
               calendar.isDate(nextExpected, equalTo: metWeeks[i], toGranularity: .weekOfYear) {
                run += 1
            } else {
                run = 1
            }
            longest = max(longest, run)
        }
        return longest
    }

    // MARK: - Unified accessors

    func currentStreak(_ task: HabitTask, asOf now: Date = Date()) -> Int {
        task.targetType == .daily
            ? dailyCurrentStreak(task, asOf: now)
            : weeklyCurrentStreak(task, asOf: now)
    }

    func longestStreak(_ task: HabitTask) -> Int {
        task.targetType == .daily
            ? dailyLongestStreak(task)
            : weeklyLongestStreak(task)
    }

    /// Completion rate over the trailing `windowDays`, expressed 0...1.
    func completionRate(_ task: HabitTask, windowDays: Int, asOf now: Date = Date()) -> Double {
        let today = calendar.startOfDay(for: now)
        guard let start = calendar.date(byAdding: .day, value: -(windowDays - 1), to: today),
              let endExclusive = calendar.date(byAdding: .day, value: 1, to: today) else { return 0 }

        if task.targetType == .daily {
            var total = 0, done = 0
            var day = start
            while day <= today {
                total += 1
                if task.completedDates.contains(DateKey.key(day)) { done += 1 }
                guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
                day = next
            }
            return total > 0 ? Double(done) / Double(total) : 0
        } else {
            let interval = DateInterval(start: start, end: endExclusive)
            let done = completions(in: interval, task: task)
            let weeks = max(1, Int((Double(windowDays) / 7.0).rounded()))
            let expected = Double(weeks * max(1, task.weeklyTarget))
            return expected > 0 ? min(1.0, Double(done) / expected) : 0
        }
    }

    // MARK: - Aggregates (across all active tasks)

    func aggregateCurrentStreak(_ tasks: [HabitTask], asOf now: Date = Date()) -> Int {
        tasks.filter { !$0.isArchived }.map { currentStreak($0, asOf: now) }.max() ?? 0
    }

    func aggregateLongestStreak(_ tasks: [HabitTask]) -> Int {
        tasks.map { longestStreak($0) }.max() ?? 0
    }

    func aggregateCompletionRate(_ tasks: [HabitTask], windowDays: Int, asOf now: Date = Date()) -> Double {
        let active = tasks.filter { !$0.isArchived }
        guard !active.isEmpty else { return 0 }
        let sum = active.map { completionRate($0, windowDays: windowDays, asOf: now) }.reduce(0, +)
        return sum / Double(active.count)
    }

    /// (done, due) for today across active tasks.
    func todayProgress(_ tasks: [HabitTask], asOf now: Date = Date()) -> (done: Int, due: Int) {
        let active = tasks.filter { !$0.isArchived }
        var due = 0, done = 0
        for t in active {
            switch t.targetType {
            case .daily:
                due += 1
                if isCompleted(t, on: now) { done += 1 }
            case .weekly:
                due += 1
                let week = weekInterval(containing: now)
                if completions(in: week, task: t) >= t.weeklyTarget || isCompleted(t, on: now) {
                    done += 1
                }
            }
        }
        return (done, due)
    }
}
