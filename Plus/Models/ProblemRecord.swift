/// ある問題を解いた回数と、正解した回数の記録。
nonisolated struct ProblemRecord: Codable, Sendable, Hashable {
    let problem: ArithmeticProblem
    let attemptCount: Int
    let correctCount: Int
}
