import Foundation
import Testing
@testable import Plus

@MainActor
struct WalletStoreTests {
    @Test func 作ると保存済みの残高を読み込む() {
        let store = WalletStore(service: MockWalletService(gold: 120))
        #expect(store.gold == 120)
        #expect(store.errorMessage == nil)
    }

    @Test func ごほうびをもらうと残高が増えもらった量が返る() {
        let service = MockWalletService(gold: 120)
        let store = WalletStore(service: service)
        #expect(store.earnReward(correctCount: 8, problemCount: 10) == 8)
        #expect(store.gold == 128)
        #expect(service.gold == 128)
    }

    @Test func 全問正解のボーナスも残高に入る() {
        let store = WalletStore(service: MockWalletService())
        #expect(store.earnReward(correctCount: 10, problemCount: 10) == 15)
        #expect(store.gold == 15)
    }

    @Test func 正解がなければ何ももらえずエラーにもならない() {
        let store = WalletStore(service: MockWalletService(gold: 5))
        #expect(store.earnReward(correctCount: 0, problemCount: 10) == 0)
        #expect(store.gold == 5)
        #expect(store.errorMessage == nil)
    }

    @Test func 保存に失敗すると0が返り残高は変わらずエラーを知らせる() {
        let service = MockWalletService(gold: 120)
        let store = WalletStore(service: service)
        service.shouldFail = true
        #expect(store.earnReward(correctCount: 8, problemCount: 10) == 0)
        #expect(store.gold == 120)
        #expect(store.errorMessage != nil)
    }

    @Test func 読み込みに失敗するとエラーを知らせる() {
        let service = MockWalletService(gold: 120)
        service.shouldFail = true
        let store = WalletStore(service: service)
        #expect(store.gold == 0)
        #expect(store.errorMessage != nil)
    }

    // MARK: - アイテム

    /// 2026年12月の `day` 日 `hour` 時を返す。
    private func date(day: Int, hour: Int = 10) -> Date {
        Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour))!
    }

    @Test func 作ると持っている数とブーストの日を読み込む() {
        let service = MockWalletService(ownedCounts: [.expBoost: 2], boostedDay: date(day: 3, hour: 0))
        let store = WalletStore(service: service, now: { date(day: 3) })
        #expect(store.count(of: .expBoost) == 2)
        #expect(store.isExperienceBoosted)
    }

    @Test func 買うと残高が値段の分減り個数が増える() {
        let service = MockWalletService(gold: 45)
        let store = WalletStore(service: service)
        #expect(store.price(of: .expBoost) == 30)
        #expect(store.canBuy(.expBoost))
        store.buy(.expBoost)
        #expect(store.gold == 15)
        #expect(store.count(of: .expBoost) == 1)
        #expect(service.gold == 15)
        #expect(!store.canBuy(.expBoost))
    }

    @Test func 残高が足りないと買えない() {
        let service = MockWalletService(gold: 29)
        let store = WalletStore(service: service)
        #expect(!store.canBuy(.expBoost))
        store.buy(.expBoost)
        #expect(store.gold == 29)
        #expect(store.count(of: .expBoost) == 0)
        #expect(service.ownedCounts.isEmpty)
    }

    @Test func 使うと個数が減り今日だけブースト中になる() {
        var now = date(day: 3)
        let store = WalletStore(service: MockWalletService(ownedCounts: [.expBoost: 2]), now: { now })
        #expect(!store.isExperienceBoosted)
        #expect(store.canUse(.expBoost))
        store.use(.expBoost)
        #expect(store.count(of: .expBoost) == 1)
        #expect(store.isExperienceBoosted)
        #expect(!store.canUse(.expBoost))
        now = date(day: 4, hour: 0)
        #expect(!store.isExperienceBoosted)
        #expect(store.canUse(.expBoost))
    }

    @Test func 持っていなければ使えない() {
        let store = WalletStore(service: MockWalletService(), now: { date(day: 3) })
        #expect(!store.canUse(.expBoost))
        store.use(.expBoost)
        #expect(!store.isExperienceBoosted)
    }

    @Test func 買う保存に失敗すると何も変わらずエラーを知らせる() {
        let service = MockWalletService(gold: 45)
        let store = WalletStore(service: service)
        service.shouldFail = true
        store.buy(.expBoost)
        #expect(store.gold == 45)
        #expect(store.count(of: .expBoost) == 0)
        #expect(store.errorMessage != nil)
    }

    @Test func 使う保存に失敗すると何も変わらずエラーを知らせる() {
        let service = MockWalletService(ownedCounts: [.expBoost: 1])
        let store = WalletStore(service: service, now: { date(day: 3) })
        service.shouldFail = true
        store.use(.expBoost)
        #expect(store.count(of: .expBoost) == 1)
        #expect(!store.isExperienceBoosted)
        #expect(store.errorMessage != nil)
    }
}
