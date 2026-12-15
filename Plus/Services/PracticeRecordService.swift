import Foundation
import SwiftData

/// 問題ごとの記録、日ごとの記録、経験値の合計を SwiftData に保存する。
struct PracticeRecordService: PracticeRecordServiceProtocol {
    private let container: ModelContainer

    /// - Parameter isStoredInMemoryOnly: `true` ならディスクに保存せず、メモリ上だけで記録する。
    init(isStoredInMemoryOnly: Bool = false) throws {
        container = try ModelContainer(
            for: ProblemRecordEntity.self, DailyRecordEntity.self, ExperienceEntity.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: isStoredInMemoryOnly)
        )
    }

    func fetchRecords() throws -> [ProblemRecord] {
        try container.mainContext.fetch(FetchDescriptor<ProblemRecordEntity>()).compactMap(makeRecord)
    }

    func fetchDailyRecords() throws -> [DailyRecord] {
        try container.mainContext.fetch(FetchDescriptor<DailyRecordEntity>()).map {
            DailyRecord(day: $0.day, attemptCount: $0.attemptCount, correctCount: $0.correctCount)
        }
    }

    func fetchExperience() throws -> Int? {
        try fetchExperienceEntity(in: container.mainContext)?.total
    }

    func record(
        _ problem: ArithmeticProblem,
        isCorrect: Bool,
        at date: Date,
        gainedExperience: Int,
        experienceBaseline: Int
    ) throws {
        let context = container.mainContext
        do {
            let entity = try fetchEntity(for: problem, in: context) ?? insertEntity(for: problem, in: context)
            entity.attemptCount += 1
            let day = Calendar.current.startOfDay(for: date)
            let daily = try fetchDailyEntity(for: day, in: context) ?? insertDailyEntity(for: day, in: context)
            daily.attemptCount += 1
            if isCorrect {
                entity.correctCount += 1
                daily.correctCount += 1
            }
            if let experience = try fetchExperienceEntity(in: context) {
                experience.total += gainedExperience
            } else {
                context.insert(ExperienceEntity(total: experienceBaseline + gainedExperience))
            }
            try context.save()
        } catch {
            // 一部だけ更新された状態を残さない。
            context.rollback()
            throw error
        }
    }

    private func fetchExperienceEntity(in context: ModelContext) throws -> ExperienceEntity? {
        try context.fetch(FetchDescriptor<ExperienceEntity>()).first
    }

    private func fetchDailyEntity(for day: Date, in context: ModelContext) throws -> DailyRecordEntity? {
        try context.fetch(FetchDescriptor<DailyRecordEntity>(predicate: #Predicate { $0.day == day })).first
    }

    private func insertDailyEntity(for day: Date, in context: ModelContext) -> DailyRecordEntity {
        let entity = DailyRecordEntity(day: day)
        context.insert(entity)
        return entity
    }

    private func fetchEntity(for problem: ArithmeticProblem, in context: ModelContext) throws -> ProblemRecordEntity? {
        let operation = problem.operation.rawValue
        let left = problem.left
        let right = problem.right
        let descriptor = FetchDescriptor<ProblemRecordEntity>(
            predicate: #Predicate { $0.operationRawValue == operation && $0.left == left && $0.right == right }
        )
        return try context.fetch(descriptor).first
    }

    private func insertEntity(for problem: ArithmeticProblem, in context: ModelContext) -> ProblemRecordEntity {
        let entity = ProblemRecordEntity(problem: problem)
        context.insert(entity)
        return entity
    }

    /// 保存形式を記録に変換する。知らない計算の種類は読み飛ばす。
    private func makeRecord(from entity: ProblemRecordEntity) -> ProblemRecord? {
        guard let operation = ArithmeticOperation(rawValue: entity.operationRawValue) else { return nil }
        return ProblemRecord(
            problem: ArithmeticProblem(left: entity.left, right: entity.right, operation: operation),
            attemptCount: entity.attemptCount,
            correctCount: entity.correctCount
        )
    }
}
