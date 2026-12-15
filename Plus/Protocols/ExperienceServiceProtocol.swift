/// 経験値とレベルを求めるインターフェース。
nonisolated protocol ExperienceServiceProtocol: Sendable {
    /// 1回答えたときにもらえる経験値を求める。
    /// - Parameters:
    ///   - achievesGoal: この答えで、今日の目標にちょうど届くか。
    ///   - isBoosted: EXPブーストが効いているか。
    func gain(isCorrect: Bool, achievesGoal: Bool, isBoosted: Bool) -> Int
    /// 経験値を保存する前の記録から、経験値の合計を求める。保存がまだないときの引き継ぎに使う。
    func totalExperience(records: [ProblemRecord], dailyRecords: [DailyRecord]) -> Int
    /// 経験値の合計から、レベルと次のレベルまでの進み具合を求める。
    func levelStatus(forTotalExperience total: Int) -> LevelStatus
}
