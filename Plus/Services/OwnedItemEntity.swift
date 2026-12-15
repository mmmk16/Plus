import SwiftData

/// 持っているアイテムの保存形式。アイテムの種類ごとに1件。`WalletService` の中だけで使う。
@Model
final class OwnedItemEntity {
    var itemRawValue: String
    var count: Int

    init(item: ShopItem) {
        itemRawValue = item.rawValue
        count = 0
    }
}
