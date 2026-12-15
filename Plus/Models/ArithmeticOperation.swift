/// 学習する計算の種類。
nonisolated enum ArithmeticOperation: String, Codable, Sendable, Hashable, CaseIterable {
    case addition
    case subtraction
    case multiplication
    case division

    /// 画面に出す名前。
    var title: String {
        switch self {
        case .addition: "足し算"
        case .subtraction: "引き算"
        case .multiplication: "掛け算"
        case .division: "割り算"
        }
    }

    /// 式に書く記号。
    var symbol: String {
        switch self {
        case .addition: "+"
        case .subtraction: "−"
        case .multiplication: "×"
        case .division: "÷"
        }
    }

    /// 一覧に出すアイコンの SF Symbols 名。
    var systemImage: String {
        switch self {
        case .addition: "plus"
        case .subtraction: "minus"
        case .multiplication: "multiply"
        case .division: "divide"
        }
    }
}
