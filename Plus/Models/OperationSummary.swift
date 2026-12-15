/// ある計算の種類について、解いた数と正解した数の合計。
nonisolated struct OperationSummary: Codable, Sendable, Hashable {
    let operation: ArithmeticOperation
    let attemptCount: Int
    let correctCount: Int
}
