import Foundation
import SwiftData

/// 日ごとの記録の保存形式。`PracticeRecordService` の中だけで使う。
@Model
final class DailyRecordEntity {
    /// その日の始まり(0時)。1日に1件。
    @Attribute(.unique) var day: Date
    var attemptCount: Int
    var correctCount: Int

    init(day: Date) {
        self.day = day
        attemptCount = 0
        correctCount = 0
    }
}
