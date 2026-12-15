import Foundation
import Testing
@testable import Plus

@MainActor
struct PracticeRecordServiceTests {
    private let service: PracticeRecordService
    private let sevenTimesEight = ArithmeticProblem(left: 7, right: 8, operation: .multiplication)

    init() throws {
        service = try PracticeRecordService(isStoredInMemoryOnly: true)
    }

    /// 2026年12月の `day` 日 `hour` 時を返す。
    private func date(day: Int, hour: Int = 10) -> Date {
        Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour))!
    }

    /// 経験値を付けずに記録する。
    private func record(_ problem: ArithmeticProblem, isCorrect: Bool, at date: Date) throws {
        try service.record(problem, isCorrect: isCorrect, at: date, gainedExperience: 0, experienceBaseline: 0)
    }

    @Test func 最初は経験値が保存されていない() throws {
        #expect(try service.fetchExperience() == nil)
    }

    @Test func 保存がなければ出発点に今回の分を足して保存する() throws {
        try service.record(sevenTimesEight, isCorrect: true, at: date(day: 3), gainedExperience: 10, experienceBaseline: 104)
        #expect(try service.fetchExperience() == 114)
    }

    @Test func 保存があれば出発点は使わずに足す() throws {
        try service.record(sevenTimesEight, isCorrect: true, at: date(day: 3), gainedExperience: 10, experienceBaseline: 104)
        try service.record(sevenTimesEight, isCorrect: false, at: date(day: 3), gainedExperience: 2, experienceBaseline: 0)
        #expect(try service.fetchExperience() == 116)
    }

    @Test func 最初は記録がない() throws {
        #expect(try service.fetchRecords().isEmpty)
        #expect(try service.fetchDailyRecords().isEmpty)
    }

    @Test func 正解を記録すると回数と正解数が1になる() throws {
        try record(sevenTimesEight, isCorrect: true, at: date(day: 3))
        #expect(try service.fetchRecords() == [ProblemRecord(problem: sevenTimesEight, attemptCount: 1, correctCount: 1)])
    }

    @Test func 不正解を記録すると回数だけが増える() throws {
        try record(sevenTimesEight, isCorrect: false, at: date(day: 3))
        #expect(try service.fetchRecords() == [ProblemRecord(problem: sevenTimesEight, attemptCount: 1, correctCount: 0)])
    }

    @Test func 同じ問題は一つの記録に加算される() throws {
        try record(sevenTimesEight, isCorrect: true, at: date(day: 3))
        try record(sevenTimesEight, isCorrect: false, at: date(day: 3))
        try record(sevenTimesEight, isCorrect: true, at: date(day: 4))
        #expect(try service.fetchRecords() == [ProblemRecord(problem: sevenTimesEight, attemptCount: 3, correctCount: 2)])
    }

    @Test func 数字が同じでも計算が違えば別の記録になる() throws {
        let sevenPlusEight = ArithmeticProblem(left: 7, right: 8, operation: .addition)
        try record(sevenTimesEight, isCorrect: true, at: date(day: 3))
        try record(sevenPlusEight, isCorrect: false, at: date(day: 3))
        let records = try service.fetchRecords()
        #expect(records.count == 2)
        #expect(records.contains(ProblemRecord(problem: sevenPlusEight, attemptCount: 1, correctCount: 0)))
    }

    @Test func 左右が逆の問題は別の記録になる() throws {
        try record(sevenTimesEight, isCorrect: true, at: date(day: 3))
        try record(ArithmeticProblem(left: 8, right: 7, operation: .multiplication), isCorrect: true, at: date(day: 3))
        #expect(try service.fetchRecords().count == 2)
    }

    @Test func 記録するとその日の数が増える() throws {
        try record(sevenTimesEight, isCorrect: true, at: date(day: 3))
        let start = Calendar.current.startOfDay(for: date(day: 3))
        #expect(try service.fetchDailyRecords() == [DailyRecord(day: start, attemptCount: 1, correctCount: 1)])
    }

    @Test func 同じ日なら時刻や問題が違っても同じ日に加算される() throws {
        try record(sevenTimesEight, isCorrect: true, at: date(day: 3, hour: 0))
        try record(ArithmeticProblem(left: 9, right: 4, operation: .addition), isCorrect: false, at: date(day: 3, hour: 23))
        let start = Calendar.current.startOfDay(for: date(day: 3))
        #expect(try service.fetchDailyRecords() == [DailyRecord(day: start, attemptCount: 2, correctCount: 1)])
    }

    @Test func 日が変わると別の日の記録になる() throws {
        try record(sevenTimesEight, isCorrect: true, at: date(day: 3, hour: 23))
        try record(sevenTimesEight, isCorrect: true, at: date(day: 4, hour: 0))
        let days = try service.fetchDailyRecords().map(\.day).sorted()
        #expect(days == [date(day: 3, hour: 0), date(day: 4, hour: 0)])
    }
}
