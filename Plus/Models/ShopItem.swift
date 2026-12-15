/// ショップで買えるアイテムの種類。
nonisolated enum ShopItem: String, Codable, Sendable, Hashable, CaseIterable, Identifiable {
    /// 使った日は、そのあと答えた分の経験値が増える。
    case expBoost

    var id: Self { self }

    /// 画面に出す名前。
    var title: String {
        switch self {
        case .expBoost: "EXPブースト"
        }
    }

    /// 画面に出す、効果の説明。倍率は `ExperienceService.boostPercent` に合わせる。
    var detail: String {
        switch self {
        case .expBoost: "使った日は、そのあと答えた分の経験値が 1.5 倍になります"
        }
    }

    /// 使っている間に出す表示。
    var activeTitle: String {
        switch self {
        case .expBoost: "EXPブースト中"
        }
    }

    /// アイコンの SF Symbols 名。
    var systemImage: String {
        switch self {
        case .expBoost: "bolt.fill"
        }
    }
}
