import Foundation
import SwiftData

/// ゴールドの残高、持っているアイテム、EXPブーストを使った日を SwiftData に保存する。学習記録とは別のファイル(`Wallet`)を使う。
struct WalletService: WalletServiceProtocol {
    private let container: ModelContainer

    /// - Parameter isStoredInMemoryOnly: `true` ならディスクに保存せず、メモリ上だけで持つ。
    init(isStoredInMemoryOnly: Bool = false) throws {
        container = try ModelContainer(
            for: WalletEntity.self, OwnedItemEntity.self, ActiveBoostEntity.self,
            configurations: ModelConfiguration("Wallet", isStoredInMemoryOnly: isStoredInMemoryOnly)
        )
    }

    func fetchGold() throws -> Int {
        try fetchEntity(in: container.mainContext)?.gold ?? 0
    }

    func addGold(_ amount: Int) throws -> Int {
        try saving { context in
            let entity = try fetchEntity(in: context) ?? insertEntity(in: context)
            entity.gold += amount
            return entity.gold
        }
    }

    func fetchOwnedCounts() throws -> [ShopItem: Int] {
        var counts: [ShopItem: Int] = [:]
        for entity in try container.mainContext.fetch(FetchDescriptor<OwnedItemEntity>()) {
            // 知らない種類のアイテムは読み飛ばす。
            guard let item = ShopItem(rawValue: entity.itemRawValue) else { continue }
            counts[item, default: 0] += entity.count
        }
        return counts
    }

    func fetchBoostedDay() throws -> Date? {
        try fetchBoostEntity(in: container.mainContext)?.day
    }

    func purchase(_ item: ShopItem, price: Int) throws {
        try saving { context in
            guard let wallet = try fetchEntity(in: context), wallet.gold >= price else {
                throw WalletError.insufficientGold
            }
            let owned = try fetchOwnedEntity(for: item, in: context) ?? insertOwnedEntity(for: item, in: context)
            wallet.gold -= price
            owned.count += 1
        }
    }

    func use(_ item: ShopItem, on date: Date) throws {
        try saving { context in
            guard let owned = try fetchOwnedEntity(for: item, in: context), owned.count > 0 else {
                throw WalletError.notOwned
            }
            switch item {
            case .expBoost:
                let day = Calendar.current.startOfDay(for: date)
                let boost = try fetchBoostEntity(in: context)
                guard boost?.day != day else { throw WalletError.alreadyUsedToday }
                if let boost {
                    boost.day = day
                } else {
                    context.insert(ActiveBoostEntity(day: day))
                }
            }
            owned.count -= 1
        }
    }

    /// 変更をまとめて保存する。途中で失敗したら、一部だけ変わった状態を残さない。
    private func saving<Result>(_ change: (ModelContext) throws -> Result) throws -> Result {
        let context = container.mainContext
        do {
            let result = try change(context)
            try context.save()
            return result
        } catch {
            context.rollback()
            throw error
        }
    }

    private func fetchEntity(in context: ModelContext) throws -> WalletEntity? {
        try context.fetch(FetchDescriptor<WalletEntity>()).first
    }

    private func insertEntity(in context: ModelContext) -> WalletEntity {
        let entity = WalletEntity()
        context.insert(entity)
        return entity
    }

    private func fetchOwnedEntity(for item: ShopItem, in context: ModelContext) throws -> OwnedItemEntity? {
        let rawValue = item.rawValue
        return try context.fetch(
            FetchDescriptor<OwnedItemEntity>(predicate: #Predicate { $0.itemRawValue == rawValue })
        ).first
    }

    private func insertOwnedEntity(for item: ShopItem, in context: ModelContext) -> OwnedItemEntity {
        let entity = OwnedItemEntity(item: item)
        context.insert(entity)
        return entity
    }

    private func fetchBoostEntity(in context: ModelContext) throws -> ActiveBoostEntity? {
        try context.fetch(FetchDescriptor<ActiveBoostEntity>()).first
    }
}
