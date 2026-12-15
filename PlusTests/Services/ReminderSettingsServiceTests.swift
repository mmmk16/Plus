import Foundation
import Testing
@testable import Plus

@MainActor
struct ReminderSettingsServiceTests {
    private let service: ReminderSettingsService

    init() throws {
        let name = "ReminderSettingsServiceTests-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: name))
        defaults.removePersistentDomain(forName: name)
        service = ReminderSettingsService(defaults: defaults)
    }

    @Test func 最初はオフで13時になる() {
        #expect(service.load() == ReminderSettings(isEnabled: false, hour: 13, minute: 0))
    }

    @Test func 保存すると読み出せる() {
        let settings = ReminderSettings(isEnabled: true, hour: 18, minute: 45)
        service.save(settings)
        #expect(service.load() == settings)
    }
}
