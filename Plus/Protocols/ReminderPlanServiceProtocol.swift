import Foundation

/// リマインダーをいつ出すかを決めるインターフェース。
nonisolated protocol ReminderPlanServiceProtocol: Sendable {
    /// これから予約する通知を、早い順に返す。オフなら空。
    /// - Parameter isGoalAchievedToday: 今日の目標を達成したか。達成していれば、今日の分は入れない。
    func plans(settings: ReminderSettings, isGoalAchievedToday: Bool, now: Date) -> [ReminderPlan]
}
