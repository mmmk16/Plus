/// 連続日数から決まる今の段階と、次の段階までの残り。
nonisolated struct StreakProgress: Codable, Sendable, Hashable {
    /// 今の段階。
    let stage: StreakStage
    /// 次の段階。いちばん上の段階では `nil`。
    let nextStage: StreakStage?
    /// 次の段階までに必要な連続日数。いちばん上の段階では `nil`。
    let daysUntilNextStage: Int?
}
