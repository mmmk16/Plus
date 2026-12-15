import Foundation
import Testing
@testable import Plus

struct ReminderPlanServiceTests {
    private let service = ReminderPlanService()
    private let enabled = ReminderSettings(isEnabled: true, hour: 13, minute: 30)

    /// 2026年12月の `day` 日 `hour` 時 `minute` 分を返す。
    private func date(day: Int, hour: Int, minute: Int = 0) -> Date {
        Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    @Test func オフなら何も予約しない() {
        let settings = ReminderSettings(isEnabled: false, hour: 13, minute: 30)
        #expect(service.plans(settings: settings, isGoalAchievedToday: false, now: date(day: 3, hour: 9)).isEmpty)
    }

    @Test func 時刻の前なら今日から7日分を設定した時刻で予約する() {
        let plans = service.plans(settings: enabled, isGoalAchievedToday: false, now: date(day: 3, hour: 9))
        #expect(plans.map(\.date) == (3...9).map { date(day: $0, hour: 13, minute: 30) })
    }

    @Test func 時刻を過ぎていれば明日から7日分になる() {
        let plans = service.plans(settings: enabled, isGoalAchievedToday: false, now: date(day: 3, hour: 13, minute: 30))
        #expect(plans.map(\.date) == (4...10).map { date(day: $0, hour: 13, minute: 30) })
    }

    @Test func 今日の目標を達成済みなら明日から7日分になる() {
        let plans = service.plans(settings: enabled, isGoalAchievedToday: true, now: date(day: 3, hour: 9))
        #expect(plans.map(\.date) == (4...10).map { date(day: $0, hour: 13, minute: 30) })
    }

    @Test func 月をまたいでも1日ずつ並ぶ() {
        let plans = service.plans(settings: enabled, isGoalAchievedToday: false, now: date(day: 29, hour: 9))
        let january4 = Calendar.current.date(from: DateComponents(year: 2027, month: 1, day: 4, hour: 13, minute: 30))!
        #expect(plans.count == 7)
        #expect(plans.last?.date == january4)
    }

    @Test func 文は空でなく同じ日は同じ文で日によって変わる() {
        let morning = service.plans(settings: enabled, isGoalAchievedToday: false, now: date(day: 3, hour: 9))
        let later = service.plans(settings: enabled, isGoalAchievedToday: false, now: date(day: 3, hour: 10))
        #expect(morning.allSatisfy { !$0.body.isEmpty })
        #expect(morning == later)
        #expect(Set(morning.map(\.body)).count > 1)
    }
}
