/// リマインダーの設定の保存と読み出しのインターフェース。
protocol ReminderSettingsServiceProtocol {
    /// 保存されている設定を返す。保存がなければ既定の設定。
    func load() -> ReminderSettings
    /// 設定を保存する。
    func save(_ settings: ReminderSettings)
}
