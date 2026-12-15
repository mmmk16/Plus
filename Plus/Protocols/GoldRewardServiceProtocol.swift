/// 学習の結果からもらえるゴールドを求めるインターフェース。
nonisolated protocol GoldRewardServiceProtocol: Sendable {
    /// 1回の学習でもらえるゴールドを返す。
    func reward(correctCount: Int, problemCount: Int) -> Int
}
