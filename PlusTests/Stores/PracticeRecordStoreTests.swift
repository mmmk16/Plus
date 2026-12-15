import Foundation
import Testing
@testable import Plus

@MainActor
struct PracticeRecordStoreTests {
    private func problem(_ left: Int, _ right: Int, _ operation: ArithmeticOperation) -> ArithmeticProblem {
        ArithmeticProblem(left: left, right: right, operation: operation)
    }

    @Test func 作ると保存済みの記録を読み込む() {
        let saved = ProblemRecord(problem: problem(7, 8, .multiplication), attemptCount: 3, correctCount: 2)
        let store = PracticeRecordStore(service: MockPracticeRecordService(records: [saved]))
        #expect(store.records == [saved])
        #expect(store.errorMessage == nil)
    }

    @Test func 記録すると一覧が更新される() {
        let store = PracticeRecordStore(service: MockPracticeRecordService())
        store.record(problem(7, 8, .multiplication), isCorrect: true)
        store.record(problem(7, 8, .multiplication), isCorrect: false)
        #expect(store.records == [ProblemRecord(problem: problem(7, 8, .multiplication), attemptCount: 2, correctCount: 1)])
    }

    @Test func 合計は全ての計算の種類を返し記録がなければ0になる() {
        let store = PracticeRecordStore(service: MockPracticeRecordService())
        store.record(problem(7, 8, .multiplication), isCorrect: true)
        store.record(problem(6, 9, .multiplication), isCorrect: false)
        store.record(problem(9, 4, .addition), isCorrect: true)
        #expect(store.summaries == [
            OperationSummary(operation: .addition, attemptCount: 1, correctCount: 1),
            OperationSummary(operation: .subtraction, attemptCount: 0, correctCount: 0),
            OperationSummary(operation: .multiplication, attemptCount: 2, correctCount: 1),
            OperationSummary(operation: .division, attemptCount: 0, correctCount: 0),
        ])
    }

    @Test func 種類ごとの記録は数の順に並ぶ() {
        let store = PracticeRecordStore(service: MockPracticeRecordService())
        for (left, right) in [(7, 8), (6, 9), (7, 2)] {
            store.record(problem(left, right, .multiplication), isCorrect: true)
        }
        store.record(problem(9, 4, .addition), isCorrect: true)
        let problems = store.records(for: .multiplication).map(\.problem)
        #expect(problems == [problem(6, 9, .multiplication), problem(7, 2, .multiplication), problem(7, 8, .multiplication)])
    }

    @Test func 読み込みに失敗するとエラーを知らせる() {
        let service = MockPracticeRecordService()
        service.shouldFail = true
        let store = PracticeRecordStore(service: service)
        #expect(store.records.isEmpty)
        #expect(store.errorMessage != nil)
    }

    @Test func 保存に失敗するとエラーを知らせ一覧は変わらない() {
        let service = MockPracticeRecordService()
        let store = PracticeRecordStore(service: service)
        service.shouldFail = true
        store.record(problem(7, 8, .multiplication), isCorrect: true)
        #expect(store.records.isEmpty)
        #expect(store.errorMessage != nil)
    }

    @Test func 保存先を使えないサービスは必ず失敗する() {
        let service = UnavailablePracticeRecordService()
        #expect(throws: PracticeRecordError.unavailable) { try service.fetchRecords() }
        #expect(throws: PracticeRecordError.unavailable) { try service.fetchDailyRecords() }
        #expect(throws: PracticeRecordError.unavailable) { try service.fetchExperience() }
        #expect(throws: PracticeRecordError.unavailable) {
            try service.record(problem(7, 8, .multiplication), isCorrect: true, at: Date(), gainedExperience: 10, experienceBaseline: 0)
        }
    }

    /// 2026年12月の `day` 日 `hour` 時を返す。
    private func date(day: Int, hour: Int = 10) -> Date {
        Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour))!
    }

    @Test func 作ると日ごとの記録も読み込む() {
        let saved = DailyRecord(day: date(day: 3, hour: 0), attemptCount: 20, correctCount: 15)
        let store = PracticeRecordStore(service: MockPracticeRecordService(dailyRecords: [saved]), now: { date(day: 3) })
        #expect(store.dailyRecords == [saved])
        #expect(store.dailyGoalStatus == DailyGoalStatus(solvedToday: 20, goal: 20, streakDays: 1, isAchieved: true))
    }

    @Test func 連続日数から段階がわかる() {
        let saved = (1...3).map { DailyRecord(day: date(day: $0, hour: 0), attemptCount: 20, correctCount: 15) }
        let store = PracticeRecordStore(service: MockPracticeRecordService(dailyRecords: saved), now: { date(day: 3) })
        #expect(store.streakProgress == StreakProgress(stage: .star, nextStage: .medal, daysUntilNextStage: 4))
    }

    @Test func 記録すると今日の数が増える() {
        let store = PracticeRecordStore(service: MockPracticeRecordService(), now: { date(day: 3) })
        #expect(store.dailyGoalStatus.solvedToday == 0)
        store.record(problem(7, 8, .multiplication), isCorrect: true)
        store.record(problem(9, 4, .addition), isCorrect: false)
        #expect(store.dailyGoalStatus.solvedToday == 2)
    }

    @Test func 記録は渡された現在時刻の日に入る() {
        var now = date(day: 3)
        let store = PracticeRecordStore(service: MockPracticeRecordService(), now: { now })
        store.record(problem(7, 8, .multiplication), isCorrect: true)
        now = date(day: 4)
        store.record(problem(7, 8, .multiplication), isCorrect: true)
        #expect(store.dailyRecords.map(\.day).sorted() == [date(day: 3, hour: 0), date(day: 4, hour: 0)])
        #expect(store.dailyGoalStatus.solvedToday == 1)
    }

    @Test func 保存に失敗すると今日の数は変わらない() {
        let service = MockPracticeRecordService()
        let store = PracticeRecordStore(service: service, now: { date(day: 3) })
        service.shouldFail = true
        store.record(problem(7, 8, .multiplication), isCorrect: true)
        #expect(store.dailyGoalStatus.solvedToday == 0)
        #expect(store.errorMessage != nil)
    }

    @Test func 目標に届いた日はカレンダーで達成になる() {
        let store = PracticeRecordStore(service: MockPracticeRecordService(), now: { date(day: 3) })
        for _ in 0..<20 { store.record(problem(7, 8, .multiplication), isCorrect: true) }
        let days = store.calendarMonth(monthOffset: 0).weeks.flatMap { $0 }.compactMap { $0 }
        #expect(days.filter(\.isAchieved).map(\.dayNumber) == [3])
    }

    @Test func カレンダーは月をずらして出せる() {
        let store = PracticeRecordStore(service: MockPracticeRecordService(), now: { date(day: 3) })
        let november = Calendar.current.date(from: DateComponents(year: 2026, month: 11, day: 1))!
        #expect(store.calendarMonth(monthOffset: -1).monthStart == november)
    }

    @Test func 保存済みの記録からレベルが決まる() {
        let saved = ProblemRecord(problem: problem(7, 8, .multiplication), attemptCount: 12, correctCount: 10)
        let store = PracticeRecordStore(service: MockPracticeRecordService(records: [saved]))
        #expect(store.levelStatus == LevelStatus(level: 2, totalExperience: 104, experienceInLevel: 4, experienceToNextLevel: 146))
    }

    @Test func 記録すると経験値が増える() {
        let store = PracticeRecordStore(service: MockPracticeRecordService(), now: { date(day: 3) })
        store.record(problem(7, 8, .multiplication), isCorrect: true)
        store.record(problem(7, 8, .multiplication), isCorrect: false)
        #expect(store.levelStatus.totalExperience == 12)
    }

    /// 記録から計算すると 104 になる保存済みの記録。
    private var savedWorth104: ProblemRecord {
        ProblemRecord(problem: problem(7, 8, .multiplication), attemptCount: 12, correctCount: 10)
    }

    @Test func 経験値の保存がなければ記録から引き継いで足す() {
        let service = MockPracticeRecordService(records: [savedWorth104])
        let store = PracticeRecordStore(service: service, now: { date(day: 3) })
        store.record(problem(9, 4, .addition), isCorrect: true)
        #expect(store.levelStatus.totalExperience == 114)
        #expect(service.experience == 114)
    }

    @Test func 経験値の保存があれば記録からは計算しない() {
        let service = MockPracticeRecordService(records: [savedWorth104], experience: 500)
        let store = PracticeRecordStore(service: service, now: { date(day: 3) })
        #expect(store.levelStatus.totalExperience == 500)
        store.record(problem(9, 4, .addition), isCorrect: true)
        #expect(store.levelStatus.totalExperience == 510)
    }

    @Test func その日の20問目だけ目標達成の経験値が付く() {
        let store = PracticeRecordStore(service: MockPracticeRecordService(), now: { date(day: 3) })
        for _ in 0..<19 { store.record(problem(7, 8, .multiplication), isCorrect: true) }
        #expect(store.levelStatus.totalExperience == 190)
        store.record(problem(7, 8, .multiplication), isCorrect: true)
        #expect(store.levelStatus.totalExperience == 250)
        store.record(problem(7, 8, .multiplication), isCorrect: true)
        #expect(store.levelStatus.totalExperience == 260)
    }

    @Test func ブースト中の答えは経験値が増える() {
        let store = PracticeRecordStore(service: MockPracticeRecordService(), now: { date(day: 3) })
        store.record(problem(7, 8, .multiplication), isCorrect: true, isBoosted: true)
        store.record(problem(7, 8, .multiplication), isCorrect: false, isBoosted: true)
        store.record(problem(7, 8, .multiplication), isCorrect: true)
        #expect(store.levelStatus.totalExperience == 28)
    }

    @Test func 保存に失敗すると経験値は変わらない() {
        let service = MockPracticeRecordService(experience: 500)
        let store = PracticeRecordStore(service: service, now: { date(day: 3) })
        service.shouldFail = true
        store.record(problem(7, 8, .multiplication), isCorrect: true)
        #expect(store.levelStatus.totalExperience == 500)
        #expect(service.experience == 500)
    }

    @Test func 読み込めていなければ読み直してから記録し経験値を消さない() {
        let service = MockPracticeRecordService(records: [savedWorth104])
        service.shouldFail = true
        let store = PracticeRecordStore(service: service, now: { date(day: 3) })
        service.shouldFail = false
        store.record(problem(9, 4, .addition), isCorrect: true)
        #expect(store.levelStatus.totalExperience == 114)
        #expect(store.errorMessage == nil)
    }
}
