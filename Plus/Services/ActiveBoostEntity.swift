import Foundation
import SwiftData

/// 最後に EXPブーストを使った日の保存形式。1件だけ持つ。`WalletService` の中だけで使う。
@Model
final class ActiveBoostEntity {
    /// 使った日の 0 時。
    var day: Date

    init(day: Date) {
        self.day = day
    }
}
