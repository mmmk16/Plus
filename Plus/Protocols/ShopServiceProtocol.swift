/// ショップの値段を求めるインターフェース。
nonisolated protocol ShopServiceProtocol: Sendable {
    /// アイテム 1 つの値段(ゴールド)。
    func price(of item: ShopItem) -> Int
}
