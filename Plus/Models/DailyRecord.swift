import Foundation

/// ある1日に答えた問題の数と、正解した数の記録。
nonisolated struct DailyRecord: Codable, Sendable, Hashable {
    /// その日の始まり(0時)。
    let day: Date
    let attemptCount: Int
    let correctCount: Int
}
