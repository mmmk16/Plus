/// 計算問題の出題と正誤判定のインターフェース。
nonisolated protocol ArithmeticServiceProtocol: Sendable {
    /// 指定した計算の、重複のない問題を最大 `count` 個返す。
    func makeProblems(for operation: ArithmeticOperation, count: Int) -> [ArithmeticProblem]
    /// 問題の正しい答えを返す。
    func answer(for problem: ArithmeticProblem) -> Int
    /// `answer` が問題の正しい答えかを返す。
    func isCorrect(_ answer: Int, for problem: ArithmeticProblem) -> Bool
}
