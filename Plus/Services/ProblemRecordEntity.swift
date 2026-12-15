import SwiftData

/// 学習記録の保存形式。`PracticeRecordService` の中だけで使う。
@Model
final class ProblemRecordEntity {
    #Unique<ProblemRecordEntity>([\.operationRawValue, \.left, \.right])

    /// `ArithmeticOperation` の `rawValue`。case 名を変えると既存の記録が読めなくなる。
    var operationRawValue: String
    var left: Int
    var right: Int
    var attemptCount: Int
    var correctCount: Int

    init(problem: ArithmeticProblem) {
        operationRawValue = problem.operation.rawValue
        left = problem.left
        right = problem.right
        attemptCount = 0
        correctCount = 0
    }
}
