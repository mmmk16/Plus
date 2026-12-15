@testable import Plus

/// 設定をメモリ上に持つテスト用のサービス。
@MainActor
final class MockReminderSettingsService: ReminderSettingsServiceProtocol {
    var settings: ReminderSettings

    init(settings: ReminderSettings = ReminderSettings(isEnabled: false, hour: 13, minute: 0)) {
        self.settings = settings
    }

    func load() -> ReminderSettings {
        settings
    }

    func save(_ settings: ReminderSettings) {
        self.settings = settings
    }
}
