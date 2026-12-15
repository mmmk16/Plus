/// 通知の許可と予約のインターフェース。
protocol ReminderNotificationServiceProtocol {
    /// いまの許可の状態を返す。
    func authorization() async -> ReminderAuthorization
    /// 通知の許可を求める。許可されたら `true`。
    func requestAuthorization() async -> Bool
    /// 予約済みのリマインダーと、届いたまま残っている通知をすべて消し、`plans` で入れ替える。
    func replaceAll(with plans: [ReminderPlan]) async throws
}
