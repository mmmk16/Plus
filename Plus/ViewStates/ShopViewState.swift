import Observation

/// ショップの画面の状態。買う・使うの前の確認と、買えない・使えない理由を管理する。
@MainActor @Observable
final class ShopViewState {
    private let walletStore: WalletStore

    /// 買うかどうかを確認しているアイテム。確認していなければ `nil`。
    var pendingPurchase: ShopItem?
    /// 使うかどうかを確認しているアイテム。確認していなければ `nil`。
    var pendingUse: ShopItem?

    init(walletStore: WalletStore) {
        self.walletStore = walletStore
    }

    /// 売っているアイテム。
    var items: [ShopItem] { ShopItem.allCases }

    /// いまの残高。
    var gold: Int { walletStore.gold }

    /// いま EXPブーストが効いているか。
    var isExperienceBoosted: Bool { walletStore.isExperienceBoosted }

    /// 保存に失敗したときの、利用者向けの説明。
    var errorMessage: String? { walletStore.errorMessage }

    func count(of item: ShopItem) -> Int { walletStore.count(of: item) }

    func price(of item: ShopItem) -> Int { walletStore.price(of: item) }

    func canBuy(_ item: ShopItem) -> Bool { walletStore.canBuy(item) }

    func canUse(_ item: ShopItem) -> Bool { walletStore.canUse(item) }

    /// 買えないときの理由。買えるなら `nil`。
    func purchaseNote(for item: ShopItem) -> String? {
        canBuy(item) ? nil : "あと\(price(of: item) - gold)ゴールドで買えます"
    }

    /// 持っていても使えないときの理由。
    func useNote(for item: ShopItem) -> String? {
        switch item {
        case .expBoost: isExperienceBoosted ? "今日はもう使っています" : nil
        }
    }

    /// 買う前の確認を出す。買えないときは出さない。
    func requestPurchase(_ item: ShopItem) {
        if canBuy(item) { pendingPurchase = item }
    }

    /// 確認していたアイテムを買う。
    func confirmPurchase() {
        guard let item = pendingPurchase else { return }
        pendingPurchase = nil
        walletStore.buy(item)
    }

    /// 使う前の確認を出す。使えないときは出さない。
    func requestUse(_ item: ShopItem) {
        if canUse(item) { pendingUse = item }
    }

    /// 確認していたアイテムを使う。
    func confirmUse() {
        guard let item = pendingUse else { return }
        pendingUse = nil
        walletStore.use(item)
    }
}
