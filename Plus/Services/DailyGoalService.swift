import Foundation

/// 1日20問の目標に対する進み具合と、連続で達成している日数、月のカレンダーを求める。
nonisolated struct DailyGoalService: DailyGoalServiceProtocol {
    /// 1日の目標の問題数。
    static let goal = 20

    private let calendar: Calendar

    init(calendar: Calendar = .current) {
        self.calendar = calendar
    }

    func status(from records: [DailyRecord], today: Date) -> DailyGoalStatus {
        let counts = Dictionary(records.map { ($0.day, $0.attemptCount) }, uniquingKeysWith: +)
        let todayStart = calendar.startOfDay(for: today)
        let solvedToday = counts[todayStart] ?? 0
        let isAchieved = solvedToday >= Self.goal
        return DailyGoalStatus(
            solvedToday: solvedToday,
            goal: Self.goal,
            streakDays: achievedDays(before: todayStart, in: counts) + (isAchieved ? 1 : 0),
            isAchieved: isAchieved
        )
    }

    func streakProgress(forStreakDays days: Int) -> StreakProgress {
        // 段階は必要な日数の少ない順に並んでいる。
        let stages = StreakStage.allCases
        let stage = stages.last { $0.minimumDays <= days } ?? .none
        let nextStage = stages.first { $0.minimumDays > days }
        return StreakProgress(
            stage: stage,
            nextStage: nextStage,
            daysUntilNextStage: nextStage.map { $0.minimumDays - days }
        )
    }

    func calendarMonth(from records: [DailyRecord], today: Date, monthOffset: Int) -> GoalCalendarMonth {
        let counts = Dictionary(records.map { ($0.day, $0.attemptCount) }, uniquingKeysWith: +)
        let todayStart = calendar.startOfDay(for: today)
        let thisMonth = calendar.dateInterval(of: .month, for: todayStart)?.start ?? todayStart
        let monthStart = calendar.date(byAdding: .month, value: monthOffset, to: thisMonth) ?? thisMonth
        let dayCount = calendar.range(of: .day, in: .month, for: monthStart)?.count ?? 0

        let days: [GoalCalendarDay?] = (0..<dayCount).compactMap { offset in
            guard let date = calendar.date(byAdding: .day, value: offset, to: monthStart) else { return nil }
            return GoalCalendarDay(
                date: date,
                dayNumber: offset + 1,
                isAchieved: (counts[date] ?? 0) >= Self.goal,
                isToday: date == todayStart
            )
        }
        // 月の初日の曜日まで、週の始まりから空きマスを入れる。最後の週も7マスにそろえる。
        let leadingCount = (calendar.component(.weekday, from: monthStart) - calendar.firstWeekday + 7) % 7
        var cells = Array(repeating: GoalCalendarDay?.none, count: leadingCount) + days
        cells += Array(repeating: nil, count: (7 - cells.count % 7) % 7)

        let symbols = calendar.veryShortStandaloneWeekdaySymbols
        let firstIndex = calendar.firstWeekday - 1
        return GoalCalendarMonth(
            monthStart: monthStart,
            weekdaySymbols: Array(symbols[firstIndex...] + symbols[..<firstIndex]),
            weeks: stride(from: 0, to: cells.count, by: 7).map { Array(cells[$0..<$0 + 7]) },
            canGoToPrevious: records.map(\.day).min().map { $0 < monthStart } ?? false,
            canGoToNext: monthOffset < 0
        )
    }

    /// `day` の前日からさかのぼって、目標を達成し続けている日数を数える。
    private func achievedDays(before day: Date, in counts: [Date: Int]) -> Int {
        var days = 0
        var current = day
        while let previous = calendar.date(byAdding: .day, value: -1, to: current),
              (counts[previous] ?? 0) >= Self.goal {
            days += 1
            current = previous
        }
        return days
    }
}
