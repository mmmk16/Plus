import Foundation
@testable import Plus

/// メモリ上の配列に記録するテスト用のサービス。`shouldFail` で失敗させられる。
@MainActor
final class MockPracticeRecordService: PracticeRecordServiceProtocol {
    struct Failure: Error {}

    var records: [ProblemRecord]
    var dailyRecords: [DailyRecord]
    var experience: Int?
    var shouldFail = false

    init(records: [ProblemRecord] = [], dailyRecords: [DailyRecord] = [], experience: Int? = nil) {
        self.records = records
        self.dailyRecords = dailyRecords
        self.experience = experience
    }

    func fetchExperience() throws -> Int? {
        if shouldFail { throw Failure() }
        return experience
    }

    func fetchRecords() throws -> [ProblemRecord] {
        if shouldFail { throw Failure() }
        return records
    }

    func fetchDailyRecords() throws -> [DailyRecord] {
        if shouldFail { throw Failure() }
        return dailyRecords
    }

    func record(
        _ problem: ArithmeticProblem,
        isCorrect: Bool,
        at date: Date,
        gainedExperience: Int,
        experienceBaseline: Int
    ) throws {
        if shouldFail { throw Failure() }
        experience = (experience ?? experienceBaseline) + gainedExperience
        let correct = isCorrect ? 1 : 0

        let old = records.first { $0.problem == problem }
        records.removeAll { $0.problem == problem }
        records.append(ProblemRecord(
            problem: problem,
            attemptCount: (old?.attemptCount ?? 0) + 1,
            correctCount: (old?.correctCount ?? 0) + correct
        ))
        addToDaily(at: date, correct: correct)
    }

    /// `date` の日に、答えた数を1つ足す。
    private func addToDaily(at date: Date, correct: Int) {
        let day = Calendar.current.startOfDay(for: date)
        let oldDaily = dailyRecords.first { $0.day == day }
        dailyRecords.removeAll { $0.day == day }
        dailyRecords.append(DailyRecord(
            day: day,
            attemptCount: (oldDaily?.attemptCount ?? 0) + 1,
            correctCount: (oldDaily?.correctCount ?? 0) + correct
        ))
    }
}
