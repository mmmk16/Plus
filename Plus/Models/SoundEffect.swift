/// 学習中に鳴らす効果音。
nonisolated enum SoundEffect: String, Codable, Sendable, Hashable, CaseIterable {
    /// 正解したときの、上がる音。
    case correct
    /// 間違えたときの、下がる音。
    case incorrect
    /// レベルが上がったときの、駆け上がる音。
    case levelUp

    /// 同梱している音声ファイルの名前(拡張子なし)。
    var fileName: String { rawValue }
}
