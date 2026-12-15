import Foundation
import Testing
@testable import Plus

@MainActor
struct WalletServiceTests {
    private let service: WalletService

    init() throws {
        service = try WalletService(isStoredInMemoryOnly: true)
    }

    @Test func 最初の残高は0になる() throws {
        #expect(try service.fetchGold() == 0)
    }

    @Test func 足すと残高が増え足した後の残高が返る() throws {
        #expect(try service.addGold(13) == 13)
        #expect(try service.fetchGold() == 13)
    }

    @Test func 二回足すと合計になる() throws {
        _ = try service.addGold(13)
        #expect(try service.addGold(8) == 21)
        #expect(try service.fetchGold() == 21)
    }

    /// 2026年12月の `day` 日 `hour` 時を返す。
    private func date(day: Int, hour: Int = 10) -> Date {
        Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour))!
    }

    @Test func 最初は何も持っておらずブーストもない() throws {
        #expect(try service.fetchOwnedCounts().isEmpty)
        #expect(try service.fetchBoostedDay() == nil)
    }

    @Test func 買うと残高が減り個数が増える() throws {
        _ = try service.addGold(70)
        try service.purchase(.expBoost, price: 30)
        try service.purchase(.expBoost, price: 30)
        #expect(try service.fetchGold() == 10)
        #expect(try service.fetchOwnedCounts() == [.expBoost: 2])
    }

    @Test func 残高が足りないと買えず何も変わらない() throws {
        _ = try service.addGold(29)
        #expect(throws: WalletError.insufficientGold) { try service.purchase(.expBoost, price: 30) }
        #expect(try service.fetchGold() == 29)
        #expect(try service.fetchOwnedCounts().isEmpty)
    }

    @Test func 使うと個数が減りその日がブーストの日になる() throws {
        _ = try service.addGold(60)
        try service.purchase(.expBoost, price: 30)
        try service.purchase(.expBoost, price: 30)
        try service.use(.expBoost, on: date(day: 3, hour: 15))
        #expect(try service.fetchOwnedCounts() == [.expBoost: 1])
        #expect(try service.fetchBoostedDay() == date(day: 3, hour: 0))
    }

    @Test func 持っていないと使えない() throws {
        #expect(throws: WalletError.notOwned) { try service.use(.expBoost, on: date(day: 3)) }
        #expect(try service.fetchBoostedDay() == nil)
    }

    @Test func 同じ日に二つは使えず次の日は使える() throws {
        _ = try service.addGold(60)
        try service.purchase(.expBoost, price: 30)
        try service.purchase(.expBoost, price: 30)
        try service.use(.expBoost, on: date(day: 3, hour: 9))
        #expect(throws: WalletError.alreadyUsedToday) { try service.use(.expBoost, on: date(day: 3, hour: 23)) }
        #expect(try service.fetchOwnedCounts() == [.expBoost: 1])
        try service.use(.expBoost, on: date(day: 4, hour: 0))
        #expect(try service.fetchOwnedCounts() == [.expBoost: 0])
        #expect(try service.fetchBoostedDay() == date(day: 4, hour: 0))
    }

    @Test func 保存先を使えないサービスは必ず失敗する() {
        let service = UnavailableWalletService()
        #expect(throws: WalletError.unavailable) { try service.fetchGold() }
        #expect(throws: WalletError.unavailable) { try service.addGold(1) }
        #expect(throws: WalletError.unavailable) { try service.fetchOwnedCounts() }
        #expect(throws: WalletError.unavailable) { try service.fetchBoostedDay() }
        #expect(throws: WalletError.unavailable) { try service.purchase(.expBoost, price: 30) }
        #expect(throws: WalletError.unavailable) { try service.use(.expBoost, on: Date()) }
    }
}
