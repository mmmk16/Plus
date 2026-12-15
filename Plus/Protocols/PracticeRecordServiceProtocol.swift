import Foundation

/// 学習記録の保存と読み出しのインターフェース。
protocol PracticeRecordServiceProtocol {
    /// 保存されているすべての問題ごとの記録を返す。
    func fetchRecords() throws -> [ProblemRecord]
    /// 保存されているすべての日ごとの記録を返す。
    func fetchDailyRecords() throws -> [DailyRecord]
    /// 保存されている経験値の合計を返す。まだ保存したことがなければ `nil`。
    func fetchExperience() throws -> Int?
    /// 問題を `date` に1回解いたことを、問題ごとの記録と日ごとの記録に保存し、経験値を足す。
    /// - Parameters:
    ///   - gainedExperience: この答えでもらう経験値。保存済みの合計に足す。
    ///   - experienceBaseline: 経験値の保存がまだないときの出発点。保存があれば使わない。
    func record(
        _ problem: ArithmeticProblem,
        isCorrect: Bool,
        at date: Date,
        gainedExperience: Int,
        experienceBaseline: Int
    ) throws
}
