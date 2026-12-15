/// いまのレベルと、次のレベルまでの進み具合。
nonisolated struct LevelStatus: Codable, Sendable, Hashable, Identifiable {
    /// いまのレベル。1 から始まる。
    let level: Int
    /// これまでにためた経験値の合計。
    let totalExperience: Int
    /// いまのレベルになってからためた経験値。
    let experienceInLevel: Int
    /// 次のレベルまでに必要な残りの経験値。
    let experienceToNextLevel: Int

    var id: Int { level }
}
