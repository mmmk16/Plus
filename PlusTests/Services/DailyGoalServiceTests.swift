import Foundation
import Testing
@testable import Plus

struct DailyGoalServiceTests {
    private let service = DailyGoalService()

    /// 2026年12月の `day` 日の0時を返す。
    private func day(_ day: Int) -> Date {
        Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: day))!
    }

    /// 「日: 答えた数」から日ごとの記録を作る。
    private func records(_ counts: [Int: Int]) -> [DailyRecord] {
        counts.map { DailyRecord(day: day($0.key), attemptCount: $0.value, correctCount: 0) }
    }

    /// 12月10日の昼を今日として状態を求める。
    private func status(_ counts: [Int: Int]) -> DailyGoalStatus {
        service.status(from: records(counts), today: day(10).addingTimeInterval(12 * 60 * 60))
    }

    @Test func 記録がなければ今日は0問で連続も0日() {
        #expect(status([:]) == DailyGoalStatus(solvedToday: 0, goal: 20, streakDays: 0, isAchieved: false))
    }

    @Test func 今日の途中なら答えた数だけが進む() {
        #expect(status([10: 6]) == DailyGoalStatus(solvedToday: 6, goal: 20, streakDays: 0, isAchieved: false))
    }

    @Test func 今日20問答えると達成になり連続1日になる() {
        #expect(status([10: 20]) == DailyGoalStatus(solvedToday: 20, goal: 20, streakDays: 1, isAchieved: true))
    }

    @Test func 目標を超えても数は増え連続は1日のまま() {
        #expect(status([10: 26]) == DailyGoalStatus(solvedToday: 26, goal: 20, streakDays: 1, isAchieved: true))
    }

    @Test func 今日まだ達成していなくても昨日までの連続は残る() {
        #expect(status([8: 20, 9: 25, 10: 3]).streakDays == 2)
        #expect(status([8: 20, 9: 25]).streakDays == 2)
    }

    @Test func 今日も達成すると連続が1日増える() {
        #expect(status([8: 20, 9: 25, 10: 20]).streakDays == 3)
    }

    @Test func 昨日が目標に届いていなければそれより前は数えない() {
        #expect(status([8: 20, 9: 19]).streakDays == 0)
        #expect(status([8: 20, 9: 19, 10: 20]).streakDays == 1)
    }

    @Test func 昨日の記録がなければ連続は途切れる() {
        #expect(status([8: 20]).streakDays == 0)
    }

    @Test func 昨日の数は今日の数に入らない() {
        #expect(status([9: 25]).solvedToday == 0)
    }

    @Test(arguments: [
        (0, StreakStage.none), (1, .flame), (2, .flame), (3, .star), (6, .star), (7, .medal),
        (13, .medal), (14, .trophy), (29, .trophy), (30, .crown), (100, .crown),
    ])
    func 連続日数で段階が決まる(days: Int, stage: StreakStage) {
        #expect(service.streakProgress(forStreakDays: days).stage == stage)
    }

    @Test func 次の段階とそこまでの日数がわかる() {
        #expect(service.streakProgress(forStreakDays: 0) == StreakProgress(stage: .none, nextStage: .flame, daysUntilNextStage: 1))
        #expect(service.streakProgress(forStreakDays: 1) == StreakProgress(stage: .flame, nextStage: .star, daysUntilNextStage: 2))
        #expect(service.streakProgress(forStreakDays: 13) == StreakProgress(stage: .medal, nextStage: .trophy, daysUntilNextStage: 1))
        #expect(service.streakProgress(forStreakDays: 14) == StreakProgress(stage: .trophy, nextStage: .crown, daysUntilNextStage: 16))
    }

    @Test func 王冠には次の段階がない() {
        #expect(service.streakProgress(forStreakDays: 45) == StreakProgress(stage: .crown, nextStage: nil, daysUntilNextStage: nil))
    }

    // MARK: - カレンダー

    /// グレゴリオ暦・日本語で、週の始まりを指定したカレンダー。1 が日曜、2 が月曜。
    private func calendar(firstWeekday: Int) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "ja_JP")
        calendar.timeZone = .current
        calendar.firstWeekday = firstWeekday
        return calendar
    }

    /// 12月3日の昼を今日として、月のカレンダーを求める。
    private func month(_ counts: [Int: Int] = [:], offset: Int = 0, firstWeekday: Int = 1, extra: [DailyRecord] = []) -> GoalCalendarMonth {
        DailyGoalService(calendar: calendar(firstWeekday: firstWeekday)).calendarMonth(
            from: records(counts) + extra,
            today: day(3).addingTimeInterval(12 * 60 * 60),
            monthOffset: offset
        )
    }

    /// 2026年11月の `day` 日の記録。
    private func novemberRecord(day: Int, count: Int) -> DailyRecord {
        DailyRecord(day: Calendar.current.date(from: DateComponents(year: 2026, month: 11, day: day))!, attemptCount: count, correctCount: 0)
    }

    @Test func 今月は31日分のマスが1日から順に並ぶ() {
        let month = month()
        let days = month.weeks.flatMap { $0 }.compactMap { $0 }
        #expect(month.monthStart == day(1))
        #expect(days.map(\.dayNumber) == Array(1...31))
        #expect(days.map(\.date) == (1...31).map(day))
    }

    @Test func 月の初めの曜日まで空きマスが入りどの週も7マスになる() {
        // 2026年12月1日は火曜。
        let month = month()
        #expect(month.weeks.allSatisfy { $0.count == 7 })
        #expect(month.weeks[0].prefix(2).allSatisfy { $0 == nil })
        #expect(month.weeks[0][2]?.dayNumber == 1)
        #expect(month.weekdaySymbols == ["日", "月", "火", "水", "木", "金", "土"])
    }

    @Test func 週の始まりが月曜なら空きマスと曜日がずれる() {
        let month = month(firstWeekday: 2)
        #expect(month.weeks[0][0] == nil)
        #expect(month.weeks[0][1]?.dayNumber == 1)
        #expect(month.weekdaySymbols == ["月", "火", "水", "木", "金", "土", "日"])
    }

    @Test func 目標に届いた日だけが達成になる() {
        let days = month([1: 20, 2: 19, 3: 26]).weeks.flatMap { $0 }.compactMap { $0 }
        #expect(days.filter(\.isAchieved).map(\.dayNumber) == [1, 3])
    }

    @Test func 今日だけが今日になる() {
        let days = month().weeks.flatMap { $0 }.compactMap { $0 }
        #expect(days.filter(\.isToday).map(\.dayNumber) == [3])
    }

    @Test func 先月を出すと11月になり今日はない() {
        let month = month(offset: -1, extra: [novemberRecord(day: 30, count: 20)])
        let days = month.weeks.flatMap { $0 }.compactMap { $0 }
        #expect(days.count == 30)
        #expect(days.allSatisfy { !$0.isToday })
        #expect(days.filter(\.isAchieved).map(\.dayNumber) == [30])
    }

    @Test func 次の月へは今月までしか動けない() {
        #expect(!month().canGoToNext)
        #expect(month(offset: -1).canGoToNext)
    }

    @Test func 前の月へはいちばん古い記録のある月まで動ける() {
        #expect(!month().canGoToPrevious)
        #expect(!month([1: 20]).canGoToPrevious)
        let november = [novemberRecord(day: 15, count: 5)]
        #expect(month(extra: november).canGoToPrevious)
        #expect(!month(offset: -1, extra: november).canGoToPrevious)
    }
}
