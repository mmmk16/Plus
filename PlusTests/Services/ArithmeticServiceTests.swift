import Testing
@testable import Plus

struct ArithmeticServiceTests {
    private let service = ArithmeticService()

    @Test func 足し算は指定した数の問題を返す() {
        #expect(service.makeProblems(for: .addition, count: 10).count == 10)
    }

    @Test func 足し算はどちらの数も一桁で答えは二桁になる() {
        for problem in service.makeProblems(for: .addition, count: 45) {
            #expect((1...9).contains(problem.left))
            #expect((1...9).contains(problem.right))
            #expect(service.answer(for: problem) >= 10)
        }
    }

    @Test func 足し算の問題は重複しない() {
        let problems = service.makeProblems(for: .addition, count: 10)
        #expect(Set(problems).count == problems.count)
    }

    @Test func 足し算の問題は45通りある() {
        #expect(Set(service.makeProblems(for: .addition, count: 45)).count == 45)
        #expect(service.makeProblems(for: .addition, count: 100).count == 45)
    }

    @Test func 足し算の答えは二つの数の和になる() {
        #expect(service.answer(for: ArithmeticProblem(left: 7, right: 8, operation: .addition)) == 15)
    }

    @Test func 足し算は正しい答えだけを正解と判定する() {
        let problem = ArithmeticProblem(left: 9, right: 4, operation: .addition)
        #expect(service.isCorrect(13, for: problem))
        #expect(!service.isCorrect(12, for: problem))
    }

    @Test func 引き算は指定した数の引き算の問題を返す() {
        let problems = service.makeProblems(for: .subtraction, count: 10)
        #expect(problems.count == 10)
        #expect(problems.allSatisfy { $0.operation == .subtraction })
    }

    @Test func 引き算は引く数が5から9で引かれる数が5から18になる() {
        for problem in service.makeProblems(for: .subtraction, count: 60) {
            #expect((5...18).contains(problem.left))
            #expect((5...9).contains(problem.right))
            #expect(service.answer(for: problem) >= 0)
        }
    }

    @Test func 引き算の問題は重複しない() {
        let problems = service.makeProblems(for: .subtraction, count: 10)
        #expect(Set(problems).count == problems.count)
    }

    @Test func 引き算の問題は60通りある() {
        #expect(Set(service.makeProblems(for: .subtraction, count: 60)).count == 60)
        #expect(service.makeProblems(for: .subtraction, count: 100).count == 60)
    }

    @Test func 引き算の答えは二つの数の差になる() {
        #expect(service.answer(for: ArithmeticProblem(left: 13, right: 7, operation: .subtraction)) == 6)
    }

    @Test func 引き算は正しい答えだけを正解と判定する() {
        let problem = ArithmeticProblem(left: 9, right: 7, operation: .subtraction)
        #expect(service.isCorrect(2, for: problem))
        #expect(!service.isCorrect(16, for: problem))
    }

    @Test func 掛け算は指定した数の掛け算の問題を返す() {
        let problems = service.makeProblems(for: .multiplication, count: 10)
        #expect(problems.count == 10)
        #expect(problems.allSatisfy { $0.operation == .multiplication })
    }

    @Test func 掛け算は6から9の段を出す() {
        for problem in service.makeProblems(for: .multiplication, count: 36) {
            #expect((6...9).contains(problem.left))
            #expect((1...9).contains(problem.right))
        }
    }

    @Test func 掛け算の問題は重複しない() {
        let problems = service.makeProblems(for: .multiplication, count: 10)
        #expect(Set(problems).count == problems.count)
    }

    @Test func 掛け算の問題は36通りある() {
        #expect(Set(service.makeProblems(for: .multiplication, count: 36)).count == 36)
        #expect(service.makeProblems(for: .multiplication, count: 100).count == 36)
    }

    @Test func 掛け算の答えは二つの数の積になる() {
        #expect(service.answer(for: ArithmeticProblem(left: 7, right: 8, operation: .multiplication)) == 56)
    }

    @Test func 掛け算は正しい答えだけを正解と判定する() {
        let problem = ArithmeticProblem(left: 6, right: 9, operation: .multiplication)
        #expect(service.isCorrect(54, for: problem))
        #expect(!service.isCorrect(15, for: problem))
    }

    @Test func 割り算は指定した数の割り算の問題を返す() {
        let problems = service.makeProblems(for: .division, count: 10)
        #expect(problems.count == 10)
        #expect(problems.allSatisfy { $0.operation == .division })
    }

    @Test func 割り算は割る数が2から9で答えが1から9の割り切れる問題になる() {
        for problem in service.makeProblems(for: .division, count: 72) {
            #expect((2...9).contains(problem.right))
            #expect(problem.left % problem.right == 0)
            #expect((1...9).contains(service.answer(for: problem)))
        }
    }

    @Test func 割り算の問題は重複しない() {
        let problems = service.makeProblems(for: .division, count: 10)
        #expect(Set(problems).count == problems.count)
    }

    @Test func 割り算の問題は72通りある() {
        #expect(Set(service.makeProblems(for: .division, count: 72)).count == 72)
        #expect(service.makeProblems(for: .division, count: 100).count == 72)
    }

    @Test func 割り算の答えは二つの数の商になる() {
        #expect(service.answer(for: ArithmeticProblem(left: 56, right: 7, operation: .division)) == 8)
    }

    @Test func 割り算は正しい答えだけを正解と判定する() {
        let problem = ArithmeticProblem(left: 12, right: 3, operation: .division)
        #expect(service.isCorrect(4, for: problem))
        #expect(!service.isCorrect(9, for: problem))
    }
}
