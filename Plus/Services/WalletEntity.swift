import SwiftData

/// ゴールドの残高の保存形式。1件だけ持つ。`WalletService` の中だけで使う。
@Model
final class WalletEntity {
    var gold: Int

    init() {
        gold = 0
    }
}
