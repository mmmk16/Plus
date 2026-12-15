import Foundation
import UserNotifications

/// 端末の通知センターに、リマインダーのローカル通知を予約する。
struct ReminderNotificationService: ReminderNotificationServiceProtocol {
    /// 通知の見出し。
    private static let title = "計算の時間です"

    func authorization() async -> ReminderAuthorization {
        switch await UNUserNotificationCenter.current().notificationSettings().authorizationStatus {
        case .notDetermined: .notDetermined
        case .denied: .denied
        case .authorized, .provisional, .ephemeral: .authorized
        @unknown default: .denied
        }
    }

    func requestAuthorization() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])) ?? false
    }

    func replaceAll(with plans: [ReminderPlan]) async throws {
        let center = UNUserNotificationCenter.current()
        // このアプリの通知はリマインダーだけなので、すべて消してから入れ直す。
        center.removeAllPendingNotificationRequests()
        // 届いたまま残っている古い知らせも片づける。
        center.removeAllDeliveredNotifications()
        for plan in plans {
            let content = UNMutableNotificationContent()
            content.title = Self.title
            content.body = plan.body
            content.sound = .default
            // 急ぎではないので、ふつうの扱いにする。
            content.interruptionLevel = .active
            let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: plan.date)
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            let identifier = "reminder-\(Int(plan.date.timeIntervalSince1970))"
            try await center.add(UNNotificationRequest(identifier: identifier, content: content, trigger: trigger))
        }
    }
}
