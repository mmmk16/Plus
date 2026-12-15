import Foundation

/// ホームのカレンダーに出す1か月分。
nonisolated struct GoalCalendarMonth: Codable, Sendable, Hashable {
    /// 月の初日の0時。
    let monthStart: Date
    /// 週の始まりから並べた曜日の記号(7つ)。
    let weekdaySymbols: [String]
    /// 週ごとの行。どの行も7マスで、日付のないマスは `nil`。
    let weeks: [[GoalCalendarDay?]]
    /// 前の月へ動けるか。いちばん古い記録のある月まで動ける。
    let canGoToPrevious: Bool
    /// 次の月へ動けるか。今月まで動ける。
    let canGoToNext: Bool
}
