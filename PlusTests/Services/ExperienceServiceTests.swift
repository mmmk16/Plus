import Foundation
import Testing
@testable import Plus

struct ExperienceServiceTests {
    private let service = ExperienceService()

    /// 解いた回数と正解した回数から、1問分の記録を作る。
    private func record(attempts: Int, correct: Int) -> ProblemRecord {
        ProblemRecord(problem: ArithmeticProblem(left: 7, right: 8, operation: .multiplication), attemptCount: attempts, correctCount: correct)
    }

    /// 2026年12月の `day` 日に `count` 問答えた記録を作る。
    private func daily(day: Int, count: Int) -> DailyRecord {
        DailyRecord(day: Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: day))!, attemptCount: count, correctCount: 0)
    }

    @Test func 記録がなければ経験値は0でレベル1になる() {
        #expect(service.totalExperience(records: [], dailyRecords: []) == 0)
        #expect(service.levelStatus(forTotalExperience: 0) == LevelStatus(level: 1, totalExperience: 0, experienceInLevel: 0, experienceToNextLevel: 100))
    }

    @Test func 正解は10で不正解は2になる() {
        #expect(service.totalExperience(records: [record(attempts: 1, correct: 1)], dailyRecords: []) == 10)
        #expect(service.totalExperience(records: [record(attempts: 1, correct: 0)], dailyRecords: []) == 2)
        #expect(service.totalExperience(records: [record(attempts: 5, correct: 3), record(attempts: 2, correct: 2)], dailyRecords: []) == 54)
    }

    @Test func 目標を達成した日は1日につき50になる() {
        #expect(service.totalExperience(records: [], dailyRecords: [daily(day: 1, count: 19)]) == 0)
        #expect(service.totalExperience(records: [], dailyRecords: [daily(day: 1, count: 20)]) == 50)
        #expect(service.totalExperience(records: [], dailyRecords: [daily(day: 1, count: 26), daily(day: 2, count: 20), daily(day: 3, count: 5)]) == 100)
    }

    @Test func 問題と達成した日の経験値を合わせる() {
        let total = service.totalExperience(records: [record(attempts: 20, correct: 18)], dailyRecords: [daily(day: 1, count: 20)])
        #expect(total == 180 + 4 + 50)
    }

    @Test(arguments: [
        (true, false, false, 10),
        (false, false, false, 2),
        (true, true, false, 60),
        (false, true, false, 52),
        (true, false, true, 15),
        (false, false, true, 3),
        (true, true, true, 90),
    ])
    func 答えたときにもらえる経験値が決まる(isCorrect: Bool, achievesGoal: Bool, isBoosted: Bool, expected: Int) {
        #expect(service.gain(isCorrect: isCorrect, achievesGoal: achievesGoal, isBoosted: isBoosted) == expected)
    }

    @Test(arguments: [
        (99, 1, 99, 1),
        (100, 2, 0, 150),
        (249, 2, 149, 1),
        (250, 3, 0, 200),
        (10_450, 20, 0, 1_050),
    ])
    func 経験値からレベルと次までの残りが決まる(total: Int, level: Int, inLevel: Int, toNext: Int) {
        #expect(service.levelStatus(forTotalExperience: total) == LevelStatus(
            level: level, totalExperience: total, experienceInLevel: inLevel, experienceToNextLevel: toNext
        ))
    }
}
