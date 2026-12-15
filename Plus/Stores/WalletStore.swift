import Observation
import SwiftUI

/// ゴールドの残高、持っているアイテム、EXPブーストの状態を保持し、ホーム・学習画面・ショップで共有する。
@MainActor @Observable
final class WalletStore {
    private let service: any WalletServiceProtocol
    private let rewardService: any GoldRewardServiceProtocol
    private let shopService: any ShopServiceProtocol
    private let now: () -> Date

    /// いまの残高。
    private(set) var gold = 0
    /// アイテムごとの持っている数。
    private var ownedCounts: [ShopItem: Int] = [:]
    /// 最後に EXPブーストを使った日(0 時)。
    private var boostedDay: Date?
    /// 読み込みや保存に失敗したときの、利用者向けの説明。
    private(set) var errorMessage: String?

    /// ディスクに保存しない Store。プレビューで使う。
    static let inMemory = make(isStoredInMemoryOnly: true)

    /// - Parameter now: 現在時刻を返す処理。テストで日付を固定するために差し替える。
    init(
        service: any WalletServiceProtocol,
        rewardService: any GoldRewardServiceProtocol = GoldRewardService(),
        shopService: any ShopServiceProtocol = ShopService(),
        now: @escaping () -> Date = Date.init
    ) {
        self.service = service
        self.rewardService = rewardService
        self.shopService = shopService
        self.now = now
        do {
            try load()
        } catch {
            errorMessage = "ゴールドを読み込めませんでした"
        }
    }

    /// 残高を保存する Store を作る。保存先を用意できなければ、エラーを知らせるだけの Store になる。
    static func make(isStoredInMemoryOnly: Bool) -> WalletStore {
        let service: any WalletServiceProtocol =
            (try? WalletService(isStoredInMemoryOnly: isStoredInMemoryOnly)) ?? UnavailableWalletService()
        return WalletStore(service: service)
    }

    /// いま EXPブーストが効いているか。使った日のうちだけ効く。
    var isExperienceBoosted: Bool {
        boostedDay == Calendar.current.startOfDay(for: now())
    }

    /// アイテムを持っている数。
    func count(of item: ShopItem) -> Int {
        ownedCounts[item, default: 0]
    }

    /// アイテム 1 つの値段。
    func price(of item: ShopItem) -> Int {
        shopService.price(of: item)
    }

    /// いまの残高でアイテムを買えるか。
    func canBuy(_ item: ShopItem) -> Bool {
        gold >= price(of: item)
    }

    /// いまアイテムを使えるか。持っていて、効果がまだ付いていないときに使える。
    func canUse(_ item: ShopItem) -> Bool {
        guard count(of: item) > 0 else { return false }
        switch item {
        case .expBoost: return !isExperienceBoosted
        }
    }

    /// 1回の学習のごほうびを残高に足し、もらった量を返す。保存に失敗したら 0 を返す。
    func earnReward(correctCount: Int, problemCount: Int) -> Int {
        let amount = rewardService.reward(correctCount: correctCount, problemCount: problemCount)
        guard amount > 0 else { return 0 }
        do {
            gold = try service.addGold(amount)
            errorMessage = nil
            return amount
        } catch {
            errorMessage = "ゴールドを保存できませんでした"
            return 0
        }
    }

    /// ゴールドを払って、アイテムを 1 つ買う。買えないときは何もしない。
    func buy(_ item: ShopItem) {
        guard canBuy(item) else { return }
        do {
            try service.purchase(item, price: price(of: item))
            try load()
            errorMessage = nil
        } catch {
            errorMessage = "買えませんでした"
        }
    }

    /// アイテムを 1 つ使い、今日の効果を付ける。使えないときは何もしない。
    func use(_ item: ShopItem) {
        guard canUse(item) else { return }
        do {
            try service.use(item, on: now())
            try load()
            errorMessage = nil
        } catch {
            errorMessage = "使えませんでした"
        }
    }

    /// 保存されている残高、持っている数、ブーストの日を読み込む。
    private func load() throws {
        let gold = try service.fetchGold()
        let ownedCounts = try service.fetchOwnedCounts()
        boostedDay = try service.fetchBoostedDay()
        self.gold = gold
        self.ownedCounts = ownedCounts
    }
}

extension EnvironmentValues {
    /// ゴールドの Store。既定値はプレビュー用で、ディスクには保存しない。
    @Entry var walletStore = WalletStore.inMemory
}
