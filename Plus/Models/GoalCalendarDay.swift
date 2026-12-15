import Foundation

/// カレンダーの1日分のマス。
nonisolated struct GoalCalendarDay: Codable, Sendable, Hashable {
    /// その日の始まり(0時)。
    let date: Date
    /// 月の中の日(1〜31)。
    let dayNumber: Int
    /// その日の目標を達成したか。
    let isAchieved: Bool
    /// 今日か。
    let isToday: Bool
}
