/// 計算の種類ごとに、間違えやすい範囲の問題を出題する。
nonisolated struct ArithmeticService: ArithmeticServiceProtocol {
    func makeProblems(for operation: ArithmeticOperation, count: Int) -> [ArithmeticProblem] {
        Array(candidates(for: operation).shuffled().prefix(count))
    }

    func answer(for problem: ArithmeticProblem) -> Int {
        switch problem.operation {
        case .addition: problem.left + problem.right
        case .subtraction: problem.left - problem.right
        case .multiplication: problem.left * problem.right
        case .division: problem.left / problem.right
        }
    }

    func isCorrect(_ answer: Int, for problem: ArithmeticProblem) -> Bool {
        answer == self.answer(for: problem)
    }

    /// 出題の候補になる問題をすべて返す。
    private func candidates(for operation: ArithmeticOperation) -> [ArithmeticProblem] {
        switch operation {
        case .addition:
            // 一桁どうしで、答えが二桁になるもの。
            problems(operation, lefts: 1...9, rights: 1...9).filter { answer(for: $0) >= 10 }
        case .subtraction:
            // 引く数が5以上で、答えが負にならないもの。引かれる数は18まで。
            problems(operation, lefts: 5...18, rights: 5...9).filter { answer(for: $0) >= 0 }
        case .multiplication:
            // 九九の6の段から9の段。
            problems(operation, lefts: 6...9, rights: 1...9)
        case .division:
            // 九九の逆。割る数と答えから作るので、必ず割り切れる。
            (2...9).flatMap { divisor in
                (1...9).map { quotient in
                    ArithmeticProblem(left: divisor * quotient, right: divisor, operation: operation)
                }
            }
        }
    }

    /// 左右の数のすべての組み合わせで問題を作る。
    private func problems(
        _ operation: ArithmeticOperation,
        lefts: ClosedRange<Int>,
        rights: ClosedRange<Int>
    ) -> [ArithmeticProblem] {
        lefts.flatMap { left in
            rights.map { right in ArithmeticProblem(left: left, right: right, operation: operation) }
        }
    }
}
