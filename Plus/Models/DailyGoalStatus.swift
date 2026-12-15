/// 今日の目標の進み具合と、目標を達成し続けている日数。
nonisolated struct DailyGoalStatus: Codable, Sendable, Hashable {
    /// 今日答えた問題の数。
    let solvedToday: Int
    /// 1日の目標の問題数。
    let goal: Int
    /// 目標を連続で達成している日数。
    let streakDays: Int
    /// 今日の目標を達成したか。
    let isAchieved: Bool
}
