import Foundation
import Testing
@testable import Plus

@MainActor
struct ShopViewStateTests {
    /// 残高と持っている EXPブーストの数を決めて、ViewState と Store を作る。
    private func make(gold: Int, boosts: Int = 0) -> (ShopViewState, WalletStore) {
        let store = WalletStore(service: MockWalletService(gold: gold, ownedCounts: [.expBoost: boosts]))
        return (ShopViewState(walletStore: store), store)
    }

    @Test func ゴールドが足りないと買えず理由が出る() {
        let (viewState, store) = make(gold: 29)
        #expect(!viewState.canBuy(.expBoost))
        #expect(viewState.purchaseNote(for: .expBoost) != nil)
        viewState.requestPurchase(.expBoost)
        #expect(viewState.pendingPurchase == nil)
        #expect(store.gold == 29)
    }

    @Test func 確認してから買うと残高が減り個数が増える() {
        let (viewState, store) = make(gold: 30)
        #expect(viewState.canBuy(.expBoost))
        #expect(viewState.purchaseNote(for: .expBoost) == nil)
        viewState.requestPurchase(.expBoost)
        #expect(viewState.pendingPurchase == .expBoost)
        #expect(store.gold == 30)
        viewState.confirmPurchase()
        #expect(viewState.pendingPurchase == nil)
        #expect(store.gold == 0)
        #expect(viewState.count(of: .expBoost) == 1)
    }

    @Test func 確認でやめると何も変わらない() {
        let (viewState, store) = make(gold: 30, boosts: 1)
        viewState.requestPurchase(.expBoost)
        viewState.pendingPurchase = nil
        viewState.confirmPurchase()
        viewState.requestUse(.expBoost)
        viewState.pendingUse = nil
        viewState.confirmUse()
        #expect(store.gold == 30)
        #expect(viewState.count(of: .expBoost) == 1)
        #expect(!viewState.isExperienceBoosted)
    }

    @Test func 持っていなければ使えない() {
        let (viewState, _) = make(gold: 0)
        #expect(!viewState.canUse(.expBoost))
        viewState.requestUse(.expBoost)
        #expect(viewState.pendingUse == nil)
    }

    @Test func 確認してから使うとブースト中になり今日はもう使えない() {
        let (viewState, _) = make(gold: 0, boosts: 2)
        #expect(viewState.canUse(.expBoost))
        #expect(viewState.useNote(for: .expBoost) == nil)
        viewState.requestUse(.expBoost)
        #expect(viewState.pendingUse == .expBoost)
        #expect(!viewState.isExperienceBoosted)
        viewState.confirmUse()
        #expect(viewState.pendingUse == nil)
        #expect(viewState.isExperienceBoosted)
        #expect(viewState.count(of: .expBoost) == 1)
        #expect(!viewState.canUse(.expBoost))
        #expect(viewState.useNote(for: .expBoost) != nil)
    }
}
