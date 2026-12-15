import SwiftData

/// 経験値の合計の保存形式。1件だけ持つ。`PracticeRecordService` の中だけで使う。
@Model
final class ExperienceEntity {
    var total: Int

    init(total: Int) {
        self.total = total
    }
}
