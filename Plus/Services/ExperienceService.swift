import Foundation

/// 答えたときにもらえる経験値と、経験値から決まるレベルを求める。
nonisolated struct ExperienceService: ExperienceServiceProtocol {
    /// 正解1回の経験値。
    static let correctPoints = 10
    /// 不正解1回の経験値。挑戦したことに少しだけ付ける。
    static let incorrectPoints = 2
    /// 今日の目標を達成した日、1日分の経験値。
    static let goalAchievedPoints = 50
    /// EXPブースト中の倍率(パーセント)。150 で 1.5 倍。
    static let boostPercent = 150
    /// レベル 1 から 2 に上がるのに必要な経験値。
    static let firstLevelCost = 100
    /// レベルが1つ上がるごとに、次に必要な経験値が増える量。
    static let levelCostStep = 50

    func gain(isCorrect: Bool, achievesGoal: Bool, isBoosted: Bool) -> Int {
        let points = (isCorrect ? Self.correctPoints : Self.incorrectPoints)
            + (achievesGoal ? Self.goalAchievedPoints : 0)
        return isBoosted ? points * Self.boostPercent / 100 : points
    }

    func totalExperience(records: [ProblemRecord], dailyRecords: [DailyRecord]) -> Int {
        let correct = records.reduce(0) { $0 + $1.correctCount }
        let incorrect = records.reduce(0) { $0 + $1.attemptCount - $1.correctCount }
        let countsByDay = Dictionary(dailyRecords.map { ($0.day, $0.attemptCount) }, uniquingKeysWith: +)
        let achievedDays = countsByDay.values.count { $0 >= DailyGoalService.goal }
        return correct * Self.correctPoints
            + incorrect * Self.incorrectPoints
            + achievedDays * Self.goalAchievedPoints
    }

    func levelStatus(forTotalExperience total: Int) -> LevelStatus {
        var level = 1
        var cost = Self.firstLevelCost
        var remaining = total
        while remaining >= cost {
            remaining -= cost
            level += 1
            cost += Self.levelCostStep
        }
        return LevelStatus(
            level: level,
            totalExperience: total,
            experienceInLevel: remaining,
            experienceToNextLevel: cost - remaining
        )
    }
}
