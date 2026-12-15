import Observation
import SwiftUI

/// リマインダーの設定と通知の許可の状態を保持し、通知の予約を作り直す。設定画面とアプリ全体で共有する。
@MainActor @Observable
final class ReminderStore {
    private let settingsService: any ReminderSettingsServiceProtocol
    private let notificationService: any ReminderNotificationServiceProtocol
    private let planService: any ReminderPlanServiceProtocol
    private let now: () -> Date
    /// 最後に知らされた、今日の目標を達成したかどうか。
    private var isGoalAchievedToday = false
    /// いちばん最後に始めた、予約の作り直し。
    private var rescheduleTask: Task<Void, Never>?

    /// いまの設定。
    private(set) var settings: ReminderSettings
    /// 通知の許可の状態。確かめるまでは `notDetermined`。
    private(set) var authorization = ReminderAuthorization.notDetermined
    /// 予約に失敗したときの、利用者向けの説明。
    private(set) var errorMessage: String?

    /// プレビュー用の Store。設定は、アプリとは別の場所に置く。
    static let preview = ReminderStore(
        settingsService: ReminderSettingsService(defaults: UserDefaults(suiteName: "preview") ?? .standard),
        notificationService: ReminderNotificationService()
    )

    /// - Parameter now: 現在時刻を返す処理。テストで日付を固定するために差し替える。
    init(
        settingsService: any ReminderSettingsServiceProtocol,
        notificationService: any ReminderNotificationServiceProtocol,
        planService: any ReminderPlanServiceProtocol = ReminderPlanService(),
        now: @escaping () -> Date = Date.init
    ) {
        self.settingsService = settingsService
        self.notificationService = notificationService
        self.planService = planService
        self.now = now
        settings = settingsService.load()
    }

    /// リマインダーを使うかを切り替える。オンにするときは、必要なら通知の許可を求める。許可されなければオフのままにする。
    func setEnabled(_ isEnabled: Bool) async {
        if isEnabled {
            authorization = await notificationService.authorization()
            if authorization == .notDetermined {
                authorization = await notificationService.requestAuthorization() ? .authorized : .denied
            }
            guard authorization == .authorized else { return }
        }
        settings.isEnabled = isEnabled
        settingsService.save(settings)
        await reschedule()
    }

    /// 通知を出す時刻を変える。
    func setTime(hour: Int, minute: Int) async {
        settings.hour = hour
        settings.minute = minute
        settingsService.save(settings)
        await reschedule()
    }

    /// 予約を作り直す。アプリが前面に来たときと、今日の目標の達成が変わったときに呼ぶ。
    func refresh(isGoalAchievedToday: Bool) async {
        self.isGoalAchievedToday = isGoalAchievedToday
        await reschedule()
    }

    /// 予約を作り直す。続けて呼ばれても予約が混ざらないよう、前の作り直しが終わってから始める。
    private func reschedule() async {
        let previous = rescheduleTask
        let task = Task {
            await previous?.value
            await replaceReminders()
        }
        rescheduleTask = task
        await task.value
    }

    /// 許可の状態を確かめ直し、予約をすべて入れ替える。オフのときと、許可されていないときは、消すだけにする。
    private func replaceReminders() async {
        authorization = await notificationService.authorization()
        let plans = authorization == .authorized
            ? planService.plans(settings: settings, isGoalAchievedToday: isGoalAchievedToday, now: now())
            : []
        do {
            try await notificationService.replaceAll(with: plans)
            errorMessage = nil
        } catch {
            errorMessage = "通知を予約できませんでした"
        }
    }
}

extension EnvironmentValues {
    /// リマインダーの Store。既定値はプレビュー用。
    @Entry var reminderStore = ReminderStore.preview
}
