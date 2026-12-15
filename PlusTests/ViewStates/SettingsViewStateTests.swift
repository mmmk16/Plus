import Foundation
import Testing
@testable import Plus

@MainActor
struct SettingsViewStateTests {
    private let viewState = SettingsViewState()

    @Test func リマインダーの時刻を今日の日時にする() {
        let date = viewState.reminderTime(for: ReminderSettings(isEnabled: true, hour: 18, minute: 45))
        #expect(Calendar.current.dateComponents([.hour, .minute], from: date) == DateComponents(hour: 18, minute: 45))
        #expect(Calendar.current.isDateInToday(date))
    }

    @Test func 選ばれた日時の時と分をリマインダーの時刻に設定する() async {
        let settings = MockReminderSettingsService()
        let store = ReminderStore(settingsService: settings, notificationService: MockReminderNotificationService())
        let date = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 3, hour: 7, minute: 5))!
        await viewState.setReminderTime(date, on: store)
        #expect(store.settings.hour == 7)
        #expect(store.settings.minute == 5)
        #expect(settings.settings.hour == 7)
    }
}
