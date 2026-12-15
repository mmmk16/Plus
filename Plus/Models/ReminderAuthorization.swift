/// 通知を出す許可の状態。
nonisolated enum ReminderAuthorization: String, Codable, Sendable, Hashable {
    /// まだ許可を求めていない。
    case notDetermined
    /// 許可されている。
    case authorized
    /// 許可されていない。本体の設定で変えられる。
    case denied
}
