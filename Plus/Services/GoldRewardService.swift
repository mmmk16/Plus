/// 1回の学習でもらえるゴールドを求める。正解へのごほうびで、不正解ではもらえない。
nonisolated struct GoldRewardService: GoldRewardServiceProtocol {
    /// 正解1問のゴールド。
    static let correctReward = 1
    /// 全問正解したときに足すゴールド。
    static let perfectBonus = 5

    func reward(correctCount: Int, problemCount: Int) -> Int {
        guard problemCount > 0 else { return 0 }
        let bonus = correctCount == problemCount ? Self.perfectBonus : 0
        return correctCount * Self.correctReward + bonus
    }
}
