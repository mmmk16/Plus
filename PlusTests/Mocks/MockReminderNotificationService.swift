@testable import Plus

/// 予約をメモリ上に持つテスト用の通知サービス。許可の状態と、求めたときの答えを決められる。
@MainActor
final class MockReminderNotificationService: ReminderNotificationServiceProtocol {
    struct Failure: Error {}

    var currentAuthorization: ReminderAuthorization
    /// 許可を求められたときに、許可するか。
    var grantsRequest: Bool
    var shouldFail = false
    private(set) var requestCount = 0
    private(set) var scheduled: [ReminderPlan] = []

    init(authorization: ReminderAuthorization = .notDetermined, grantsRequest: Bool = true) {
        currentAuthorization = authorization
        self.grantsRequest = grantsRequest
    }

    func authorization() async -> ReminderAuthorization {
        currentAuthorization
    }

    func requestAuthorization() async -> Bool {
        requestCount += 1
        currentAuthorization = grantsRequest ? .authorized : .denied
        return grantsRequest
    }

    func replaceAll(with plans: [ReminderPlan]) async throws {
        if shouldFail { throw Failure() }
        // 本物と同じく、1件ずつ間を空けて入れる。
        scheduled = []
        for plan in plans {
            await Task.yield()
            scheduled.append(plan)
        }
    }
}
