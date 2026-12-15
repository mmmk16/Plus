import Foundation

/// 学習記録の保存で起きるエラー。
enum PracticeRecordError: Error {
    /// 保存先を用意できなかった。
    case unavailable
}

/// 保存先を用意できなかったときに使う、必ず失敗するサービス。
struct UnavailablePracticeRecordService: PracticeRecordServiceProtocol {
    func fetchRecords() throws -> [ProblemRecord] {
        throw PracticeRecordError.unavailable
    }

    func fetchDailyRecords() throws -> [DailyRecord] {
        throw PracticeRecordError.unavailable
    }

    func fetchExperience() throws -> Int? {
        throw PracticeRecordError.unavailable
    }

    func record(
        _ problem: ArithmeticProblem,
        isCorrect: Bool,
        at date: Date,
        gainedExperience: Int,
        experienceBaseline: Int
    ) throws {
        throw PracticeRecordError.unavailable
    }
}
