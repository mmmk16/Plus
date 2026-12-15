/// 学習中に間違えた問題と、その正しい答え。
nonisolated struct PracticeMistake: Codable, Sendable, Hashable {
    let problem: ArithmeticProblem
    let correctAnswer: Int
}
