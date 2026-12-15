/// 1回の学習の結果。結果画面の表示1つ分。
nonisolated struct PracticeResult: Codable, Sendable, Hashable {
    /// 正解した数。
    let correctCount: Int
    /// 出題した数。
    let problemCount: Int
    /// 今回の学習でもらった経験値。
    let gainedExperience: Int
    /// 今回の学習に、EXPブーストの効いた答えがあったか。
    let isExperienceBoosted: Bool
    /// 今回の学習でもらったゴールド。結果画面まで進む前は 0。
    let gainedGold: Int
    /// いまのゴールドの残高。
    let goldBalance: Int
    /// 学習を始めたときのレベルと進み具合。
    let levelStatusBefore: LevelStatus
    /// いまのレベルと、次のレベルまでの進み具合。
    let levelStatus: LevelStatus
    /// 間違えた問題。出題した順に並ぶ。
    let mistakes: [PracticeMistake]
}
