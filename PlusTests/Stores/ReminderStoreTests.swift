import Foundation
import Testing
@testable import Plus

@MainActor
struct ReminderStoreTests {
    /// 2026年12月の `day` 日 `hour` 時 `minute` 分を返す。
    private func date(day: Int, hour: Int, minute: Int = 0) -> Date {
        Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    /// 12月3日 9時を現在として Store を作る。
    private func makeStore(
        settings: MockReminderSettingsService? = nil,
        notifications: MockReminderNotificationService
    ) -> ReminderStore {
        ReminderStore(
            settingsService: settings ?? MockReminderSettingsService(),
            notificationService: notifications,
            now: { date(day: 3, hour: 9) }
        )
    }

    private var enabledSettings: MockReminderSettingsService {
        MockReminderSettingsService(settings: ReminderSettings(isEnabled: true, hour: 13, minute: 0))
    }

    @Test func 作ると保存済みの設定を読み込む() {
        let store = makeStore(settings: enabledSettings, notifications: MockReminderNotificationService())
        #expect(store.settings == ReminderSettings(isEnabled: true, hour: 13, minute: 0))
    }

    @Test func オンにすると許可を求め許可されたら予約する() async {
        let settings = MockReminderSettingsService()
        let notifications = MockReminderNotificationService(authorization: .notDetermined, grantsRequest: true)
        let store = makeStore(settings: settings, notifications: notifications)
        await store.setEnabled(true)
        #expect(notifications.requestCount == 1)
        #expect(store.settings.isEnabled)
        #expect(settings.settings.isEnabled)
        #expect(store.authorization == .authorized)
        #expect(notifications.scheduled.map(\.date) == (3...9).map { date(day: $0, hour: 13) })
    }

    @Test func 許可されなければオフのままで予約しない() async {
        let settings = MockReminderSettingsService()
        let notifications = MockReminderNotificationService(authorization: .notDetermined, grantsRequest: false)
        let store = makeStore(settings: settings, notifications: notifications)
        await store.setEnabled(true)
        #expect(!store.settings.isEnabled)
        #expect(!settings.settings.isEnabled)
        #expect(store.authorization == .denied)
        #expect(notifications.scheduled.isEmpty)
    }

    @Test func 許可済みなら求め直さずに予約する() async {
        let notifications = MockReminderNotificationService(authorization: .authorized)
        let store = makeStore(notifications: notifications)
        await store.setEnabled(true)
        #expect(notifications.requestCount == 0)
        #expect(notifications.scheduled.count == 7)
    }

    @Test func 本体の設定で切られていればオンにできず求め直さない() async {
        let notifications = MockReminderNotificationService(authorization: .denied)
        let store = makeStore(notifications: notifications)
        await store.setEnabled(true)
        #expect(notifications.requestCount == 0)
        #expect(!store.settings.isEnabled)
        #expect(store.authorization == .denied)
    }

    @Test func オフにすると予約がすべて消える() async {
        let settings = enabledSettings
        let notifications = MockReminderNotificationService(authorization: .authorized)
        let store = makeStore(settings: settings, notifications: notifications)
        await store.refresh(isGoalAchievedToday: false)
        #expect(notifications.scheduled.count == 7)
        await store.setEnabled(false)
        #expect(!settings.settings.isEnabled)
        #expect(notifications.scheduled.isEmpty)
    }

    @Test func 時刻を変えると保存して新しい時刻で予約し直す() async {
        let settings = enabledSettings
        let notifications = MockReminderNotificationService(authorization: .authorized)
        let store = makeStore(settings: settings, notifications: notifications)
        await store.setTime(hour: 18, minute: 45)
        #expect(settings.settings == ReminderSettings(isEnabled: true, hour: 18, minute: 45))
        #expect(notifications.scheduled.first?.date == date(day: 3, hour: 18, minute: 45))
    }

    @Test func 今日の目標を達成済みなら今日の分は予約しない() async {
        let notifications = MockReminderNotificationService(authorization: .authorized)
        let store = makeStore(settings: enabledSettings, notifications: notifications)
        await store.refresh(isGoalAchievedToday: true)
        #expect(notifications.scheduled.first?.date == date(day: 4, hour: 13))
        await store.setTime(hour: 14, minute: 0)
        #expect(notifications.scheduled.first?.date == date(day: 4, hour: 14))
    }

    @Test func 本体の設定で切られたら予約を消して状態を知らせる() async {
        let notifications = MockReminderNotificationService(authorization: .authorized)
        let store = makeStore(settings: enabledSettings, notifications: notifications)
        await store.refresh(isGoalAchievedToday: false)
        notifications.currentAuthorization = .denied
        await store.refresh(isGoalAchievedToday: false)
        #expect(store.authorization == .denied)
        #expect(store.settings.isEnabled)
        #expect(notifications.scheduled.isEmpty)
    }

    @Test func 予約に失敗するとエラーを知らせ次に成功すると消える() async {
        let notifications = MockReminderNotificationService(authorization: .authorized)
        let store = makeStore(settings: enabledSettings, notifications: notifications)
        notifications.shouldFail = true
        await store.refresh(isGoalAchievedToday: false)
        #expect(store.errorMessage != nil)
        notifications.shouldFail = false
        await store.refresh(isGoalAchievedToday: false)
        #expect(store.errorMessage == nil)
    }

    @Test func 続けて変えても予約が混ざらず最後の設定だけになる() async {
        let notifications = MockReminderNotificationService(authorization: .authorized)
        let store = makeStore(settings: enabledSettings, notifications: notifications)
        async let first: Void = store.setTime(hour: 14, minute: 0)
        async let second: Void = store.setTime(hour: 15, minute: 0)
        _ = await (first, second)
        let hours = notifications.scheduled.map { Calendar.current.component(.hour, from: $0.date) }
        #expect(hours == Array(repeating: store.settings.hour, count: 7))
    }
}
