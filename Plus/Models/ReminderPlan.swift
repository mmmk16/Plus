import Foundation

/// 予約する通知1件分。
nonisolated struct ReminderPlan: Codable, Sendable, Hashable {
    /// 通知を出す日時。
    let date: Date
    /// 通知に出す文。
    let body: String
}
