/// 学習のリマインダー(通知)の設定。
nonisolated struct ReminderSettings: Codable, Sendable, Hashable {
    /// リマインダーを使うか。
    var isEnabled: Bool
    /// 通知を出す時刻の時(0〜23)。
    var hour: Int
    /// 通知を出す時刻の分(0〜59)。
    var minute: Int
}
