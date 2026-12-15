@testable import Plus

/// 正解1回でレベルが1つ上がるテスト用のサービス。少ない問題数でレベルを大きく動かせる。
struct MockExperienceService: ExperienceServiceProtocol {
    func gain(isCorrect: Bool, achievesGoal: Bool, isBoosted: Bool) -> Int {
        isCorrect ? 1 : 0
    }

    func totalExperience(records: [ProblemRecord], dailyRecords: [DailyRecord]) -> Int {
        records.reduce(0) { $0 + $1.correctCount }
    }

    func levelStatus(forTotalExperience total: Int) -> LevelStatus {
        LevelStatus(level: total + 1, totalExperience: total, experienceInLevel: 0, experienceToNextLevel: 1)
    }
}
