import Foundation

/// 今日の目標と連続日数を求めるインターフェース。
nonisolated protocol DailyGoalServiceProtocol: Sendable {
    /// 日ごとの記録から、`today` 時点の目標の状態を求める。
    func status(from records: [DailyRecord], today: Date) -> DailyGoalStatus
    /// 連続日数から、今の段階と次の段階までの残りを求める。
    func streakProgress(forStreakDays days: Int) -> StreakProgress
    /// 日ごとの記録から、月のカレンダーを作る。`monthOffset` は今月から何か月ずらすか(0 が今月、-1 が先月)。
    func calendarMonth(from records: [DailyRecord], today: Date, monthOffset: Int) -> GoalCalendarMonth
}
