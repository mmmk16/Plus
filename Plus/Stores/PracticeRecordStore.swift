import Observation
import SwiftUI

/// 学習記録と今日の目標の状態を保持し、ホーム・記録の詳細・学習画面で共有する。
@MainActor @Observable
final class PracticeRecordStore {
    private let service: any PracticeRecordServiceProtocol
    private let goalService: any DailyGoalServiceProtocol
    private let experienceService: any ExperienceServiceProtocol
    private let now: () -> Date

    /// 解いたことのある問題の記録。
    private(set) var records: [ProblemRecord] = []
    /// 日ごとの記録。
    private(set) var dailyRecords: [DailyRecord] = []
    /// これまでにためた経験値の合計。
    private(set) var experience = 0
    /// 読み込みや保存に失敗したときの、利用者向けの説明。
    private(set) var errorMessage: String?
    /// 保存されている記録を読み込めているか。
    private var isLoaded = false

    /// ディスクに保存しない Store。プレビューで使う。
    static let inMemory = make(isStoredInMemoryOnly: true)

    /// - Parameter now: 現在時刻を返す処理。テストで日付を固定するために差し替える。
    init(
        service: any PracticeRecordServiceProtocol,
        goalService: any DailyGoalServiceProtocol = DailyGoalService(),
        experienceService: any ExperienceServiceProtocol = ExperienceService(),
        now: @escaping () -> Date = Date.init
    ) {
        self.service = service
        self.goalService = goalService
        self.experienceService = experienceService
        self.now = now
        reload()
    }

    /// 記録を保存する Store を作る。保存先を用意できなければ、エラーを知らせるだけの Store になる。
    static func make(isStoredInMemoryOnly: Bool) -> PracticeRecordStore {
        let service: any PracticeRecordServiceProtocol =
            (try? PracticeRecordService(isStoredInMemoryOnly: isStoredInMemoryOnly)) ?? UnavailablePracticeRecordService()
        return PracticeRecordStore(service: service)
    }

    /// 今日の目標の進み具合と連続日数。
    var dailyGoalStatus: DailyGoalStatus {
        goalService.status(from: dailyRecords, today: now())
    }

    /// 連続日数から決まる段階と、次の段階までの残り。
    var streakProgress: StreakProgress {
        goalService.streakProgress(forStreakDays: dailyGoalStatus.streakDays)
    }

    /// 経験値の合計から決まる、いまのレベルと次のレベルまでの進み具合。
    var levelStatus: LevelStatus {
        experienceService.levelStatus(forTotalExperience: experience)
    }

    /// 今月から `monthOffset` か月ずらした月のカレンダー。0 が今月、-1 が先月。
    func calendarMonth(monthOffset: Int) -> GoalCalendarMonth {
        goalService.calendarMonth(from: dailyRecords, today: now(), monthOffset: monthOffset)
    }

    /// 計算の種類ごとの合計。記録のない種類は 0 になる。
    var summaries: [OperationSummary] {
        ArithmeticOperation.allCases.map { operation in
            let records = records.filter { $0.problem.operation == operation }
            return OperationSummary(
                operation: operation,
                attemptCount: records.reduce(0) { $0 + $1.attemptCount },
                correctCount: records.reduce(0) { $0 + $1.correctCount }
            )
        }
    }

    /// ある計算の種類の記録を、左の数、右の数の順に並べて返す。
    func records(for operation: ArithmeticOperation) -> [ProblemRecord] {
        records
            .filter { $0.problem.operation == operation }
            .sorted { ($0.problem.left, $0.problem.right) < ($1.problem.left, $1.problem.right) }
    }

    /// 問題をいま1回解いたことを記録し、経験値を足す。失敗しても学習は続けられる。
    /// - Parameter isBoosted: EXPブーストが効いているか。
    func record(_ problem: ArithmeticProblem, isCorrect: Bool, isBoosted: Bool = false) {
        // 読み込めていない記録を出発点にして、これまでの経験値を消さない。
        if !isLoaded { reload() }
        guard isLoaded else { return }
        let date = now()
        let goal = goalService.status(from: dailyRecords, today: date)
        let gained = experienceService.gain(
            isCorrect: isCorrect,
            achievesGoal: goal.solvedToday + 1 == goal.goal,
            isBoosted: isBoosted
        )
        do {
            try service.record(
                problem,
                isCorrect: isCorrect,
                at: date,
                gainedExperience: gained,
                experienceBaseline: experience
            )
        } catch {
            errorMessage = "記録を保存できませんでした"
            return
        }
        reload()
    }

    /// 保存されている記録を読み直す。日付が変わったあとの表示の更新にも使う。
    func reload() {
        do {
            let records = try service.fetchRecords()
            let dailyRecords = try service.fetchDailyRecords()
            // 経験値を保存する前の記録は、記録から計算した値を引き継ぐ。
            experience = try service.fetchExperience()
                ?? experienceService.totalExperience(records: records, dailyRecords: dailyRecords)
            self.records = records
            self.dailyRecords = dailyRecords
            isLoaded = true
            errorMessage = nil
        } catch {
            isLoaded = false
            errorMessage = "記録を読み込めませんでした"
        }
    }
}

extension EnvironmentValues {
    /// 学習記録の Store。既定値はプレビュー用で、ディスクには保存しない。
    @Entry var practiceRecordStore = PracticeRecordStore.inMemory
}
