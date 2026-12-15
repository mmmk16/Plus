/// 連続日数に応じて上がっていく段階。ホームのアイコンの形と色を決める。
nonisolated enum StreakStage: String, Codable, Sendable, Hashable, CaseIterable {
    case none
    case flame
    case star
    case medal
    case trophy
    case crown

    /// この段階になるのに必要な連続日数。
    var minimumDays: Int {
        switch self {
        case .none: 0
        case .flame: 1
        case .star: 3
        case .medal: 7
        case .trophy: 14
        case .crown: 30
        }
    }

    /// 段階の名前。
    var title: String {
        switch self {
        case .none: "まだなし"
        case .flame: "炎"
        case .star: "星"
        case .medal: "メダル"
        case .trophy: "トロフィー"
        case .crown: "王冠"
        }
    }

    /// 段階を表す SF Symbols の名前。
    var systemImage: String {
        switch self {
        case .none: "flame"
        case .flame: "flame.fill"
        case .star: "star.fill"
        case .medal: "medal.fill"
        case .trophy: "trophy.fill"
        case .crown: "crown.fill"
        }
    }
}
