import Foundation

/// ゴールドの残高と、持っているアイテムの保存と読み出しのインターフェース。
protocol WalletServiceProtocol {
    /// 保存されている残高を返す。まだ何ももらっていなければ 0。
    func fetchGold() throws -> Int
    /// 残高に `amount` を足して保存し、足した後の残高を返す。
    func addGold(_ amount: Int) throws -> Int
    /// アイテムごとの持っている数を返す。買ったことのないアイテムは入らない。
    func fetchOwnedCounts() throws -> [ShopItem: Int]
    /// 最後に EXPブーストを使った日(0 時)を返す。使ったことがなければ `nil`。
    func fetchBoostedDay() throws -> Date?
    /// 残高から `price` を引き、アイテムを 1 つ増やす。足りなければ `WalletError.insufficientGold`。
    func purchase(_ item: ShopItem, price: Int) throws
    /// アイテムを 1 つ減らし、`date` の日に効果を付ける。
    /// 持っていなければ `WalletError.notOwned`、その日すでに使っていれば `WalletError.alreadyUsedToday`。
    func use(_ item: ShopItem, on date: Date) throws
}
