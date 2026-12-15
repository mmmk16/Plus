@testable import Plus

/// 決まった問題列を返すテスト用のサービス。指定された演算の問題だけを返す。
struct MockArithmeticService: ArithmeticServiceProtocol {
    var problems: [ArithmeticProblem]

    func makeProblems(for operation: ArithmeticOperation, count: Int) -> [ArithmeticProblem] {
        Array(problems.filter { $0.operation == operation }.prefix(count))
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
}
