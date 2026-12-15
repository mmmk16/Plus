/// 計算の問題。足し算なら `left + right`、引き算なら `left - right`、掛け算なら `left × right`、割り算なら `left ÷ right` を表す。
nonisolated struct ArithmeticProblem: Codable, Sendable, Hashable {
    let left: Int
    let right: Int
    let operation: ArithmeticOperation
}
