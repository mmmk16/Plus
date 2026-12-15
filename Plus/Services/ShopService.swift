/// ショップのアイテムの値段を決める。
nonisolated struct ShopService: ShopServiceProtocol {
    /// EXPブースト 1 つの値段。
    static let expBoostPrice = 30

    func price(of item: ShopItem) -> Int {
        switch item {
        case .expBoost: Self.expBoostPrice
        }
    }
}
