import Foundation

/// リマインダーを出す日時と文を決める。1日1件を、決めた日数分だけ先まで並べる。
nonisolated struct ReminderPlanService: ReminderPlanServiceProtocol {
    /// 先まで予約する日数。アプリを開かない日が続いたら、この日数で通知が止まる。
    static let dayCount = 7
    /// 通知に出す文。命令ではなく、誘う言い方にする。日ごとに順に使う。
    static let messages = [
        "今日の問題が待っています。",
        "5分だけ、計算をしてみませんか。",
        "今日の目標まで、あと少しがんばってみませんか。",
        "計算の時間です。今日もいっしょにやりましょう。",
    ]

    private let calendar: Calendar

    init(calendar: Calendar = .current) {
        self.calendar = calendar
    }

    func plans(settings: ReminderSettings, isGoalAchievedToday: Bool, now: Date) -> [ReminderPlan] {
        guard settings.isEnabled else { return [] }
        let today = calendar.startOfDay(for: now)
        // 今日の分から順に見て、もう出さない日(達成済みの今日、時刻を過ぎた今日)を除く。
        return (0...Self.dayCount).compactMap { offset -> ReminderPlan? in
            guard let day = calendar.date(byAdding: .day, value: offset, to: today),
                  let date = calendar.date(bySettingHour: settings.hour, minute: settings.minute, second: 0, of: day),
                  date > now,
                  !(offset == 0 && isGoalAchievedToday) else { return nil }
            return ReminderPlan(date: date, body: message(for: day))
        }
        .prefix(Self.dayCount)
        .map(\.self)
    }

    /// その日の文。同じ日は、いつ求めても同じ文になる。
    private func message(for day: Date) -> String {
        let ordinal = calendar.ordinality(of: .day, in: .era, for: day) ?? 0
        return Self.messages[ordinal % Self.messages.count]
    }
}
