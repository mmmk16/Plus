/// ホームから進む画面。
nonisolated enum HomeRoute: Codable, Sendable, Hashable {
    /// 計算の種類を選ぶ画面。
    case operationSelection
    /// 学習画面。
    case practice(ArithmeticOperation)
    /// 問題ごとの記録の一覧。
    case recordDetail(ArithmeticOperation)
}
