import Foundation

/// リマインダーの設定を UserDefaults に保存する。
struct ReminderSettingsService: ReminderSettingsServiceProtocol {
    /// 保存がないときの設定。オフで、時刻は 13:00。
    static let defaultSettings = ReminderSettings(isEnabled: false, hour: 13, minute: 0)
    private static let key = "reminderSettings"

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func load() -> ReminderSettings {
        guard let data = defaults.data(forKey: Self.key),
              let settings = try? JSONDecoder().decode(ReminderSettings.self, from: data) else {
            return Self.defaultSettings
        }
        return settings
    }

    func save(_ settings: ReminderSettings) {
        defaults.set(try? JSONEncoder().encode(settings), forKey: Self.key)
    }
}
