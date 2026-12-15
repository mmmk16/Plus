import Foundation
@testable import Plus

/// メモリ上に残高と持ち物を持つテスト用のサービス。`shouldFail` で失敗させられる。
@MainActor
final class MockWalletService: WalletServiceProtocol {
    struct Failure: Error {}

    var gold: Int
    var ownedCounts: [ShopItem: Int]
    var boostedDay: Date?
    var shouldFail = false

    init(gold: Int = 0, ownedCounts: [ShopItem: Int] = [:], boostedDay: Date? = nil) {
        self.gold = gold
        self.ownedCounts = ownedCounts
        self.boostedDay = boostedDay
    }

    func fetchGold() throws -> Int {
        if shouldFail { throw Failure() }
        return gold
    }

    func addGold(_ amount: Int) throws -> Int {
        if shouldFail { throw Failure() }
        gold += amount
        return gold
    }

    func fetchOwnedCounts() throws -> [ShopItem: Int] {
        if shouldFail { throw Failure() }
        return ownedCounts
    }

    func fetchBoostedDay() throws -> Date? {
        if shouldFail { throw Failure() }
        return boostedDay
    }

    func purchase(_ item: ShopItem, price: Int) throws {
        if shouldFail { throw Failure() }
        guard gold >= price else { throw WalletError.insufficientGold }
        gold -= price
        ownedCounts[item, default: 0] += 1
    }

    func use(_ item: ShopItem, on date: Date) throws {
        if shouldFail { throw Failure() }
        let day = Calendar.current.startOfDay(for: date)
        guard ownedCounts[item, default: 0] > 0 else { throw WalletError.notOwned }
        guard boostedDay != day else { throw WalletError.alreadyUsedToday }
        ownedCounts[item, default: 0] -= 1
        boostedDay = day
    }
}
