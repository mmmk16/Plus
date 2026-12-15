import Foundation

/// ゴールドとアイテムの保存で起きるエラー。
enum WalletError: Error {
    /// 保存先を用意できなかった。
    case unavailable
    /// 残高が値段に足りない。
    case insufficientGold
    /// アイテムを持っていない。
    case notOwned
    /// その日はすでに使っている。
    case alreadyUsedToday
}

/// 保存先を用意できなかったときに使う、必ず失敗するサービス。
struct UnavailableWalletService: WalletServiceProtocol {
    func fetchGold() throws -> Int {
        throw WalletError.unavailable
    }

    func addGold(_ amount: Int) throws -> Int {
        throw WalletError.unavailable
    }

    func fetchOwnedCounts() throws -> [ShopItem: Int] {
        throw WalletError.unavailable
    }

    func fetchBoostedDay() throws -> Date? {
        throw WalletError.unavailable
    }

    func purchase(_ item: ShopItem, price: Int) throws {
        throw WalletError.unavailable
    }

    func use(_ item: ShopItem, on date: Date) throws {
        throw WalletError.unavailable
    }
}
