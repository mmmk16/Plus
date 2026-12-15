import Foundation
import Testing
@testable import Plus

@MainActor
struct PracticeViewStateTests {
    private let recordStore = PracticeRecordStore(service: MockPracticeRecordService())
    private let soundService = MockSoundEffectService()
    private let walletService = MockWalletService(gold: 100, ownedCounts: [.expBoost: 1])
    private let walletStore: WalletStore

    init() {
        walletStore = WalletStore(service: walletService)
    }

    /// 9+1, 9+2, 9+3 の3問を出題する ViewState を開始済みで返す。
    private func makeStartedViewState() -> PracticeViewState {
        let problems = (1...3).map { ArithmeticProblem(left: 9, right: $0, operation: .addition) }
        let viewState = PracticeViewState(operation: .addition, service: MockArithmeticService(problems: problems), recordStore: recordStore, soundService: soundService,
            walletStore: walletStore)
        viewState.startIfNeeded()
        return viewState
    }

    /// 現在の問題に `number` と答える。
    private func answer(_ number: Int, on viewState: PracticeViewState) {
        for character in String(number) {
            viewState.appendDigit(character.wholeNumberValue!)
        }
        viewState.submit()
    }

    @Test func 開始すると1問目が出る() {
        let viewState = makeStartedViewState()
        #expect(viewState.currentProblem == ArithmeticProblem(left: 9, right: 1, operation: .addition))
        #expect(viewState.progressText == "1 / 3")
        #expect(viewState.phase == .answering)
        #expect(viewState.input.isEmpty)
    }

    @Test func 一回の学習は10問になる() {
        let problems = (1...12).map { ArithmeticProblem(left: 9, right: $0, operation: .addition) }
        let viewState = PracticeViewState(operation: .addition, service: MockArithmeticService(problems: problems), recordStore: recordStore, soundService: soundService,
            walletStore: walletStore)
        viewState.startIfNeeded()
        #expect(viewState.problemCount == 10)
    }

    @Test func 式は未入力なら答えの位置に疑問符を出す() {
        let viewState = makeStartedViewState()
        #expect(viewState.expressionText == "9 + 1 = ?")
        viewState.appendDigit(1)
        #expect(viewState.expressionText == "9 + 1 = 1")
    }

    @Test func 何か入力するまで答えられない() {
        let viewState = makeStartedViewState()
        #expect(!viewState.canSubmit)
        viewState.appendDigit(1)
        #expect(viewState.canSubmit)
    }

    @Test func 数字は二桁までしか入力できない() {
        let viewState = makeStartedViewState()
        viewState.appendDigit(1)
        viewState.appendDigit(2)
        viewState.appendDigit(3)
        #expect(viewState.input == "12")
    }

    @Test func 消すと最後の一文字が消える() {
        let viewState = makeStartedViewState()
        viewState.appendDigit(1)
        viewState.appendDigit(2)
        viewState.deleteLastDigit()
        #expect(viewState.input == "1")
        viewState.deleteLastDigit()
        viewState.deleteLastDigit()
        #expect(viewState.input.isEmpty)
    }

    @Test func 入力が空のまま答えても進まない() {
        let viewState = makeStartedViewState()
        viewState.submit()
        #expect(viewState.phase == .answering)
    }

    @Test func 正しく答えると正解数が増える() {
        let viewState = makeStartedViewState()
        answer(10, on: viewState)
        #expect(viewState.phase == .answered(isCorrect: true))
        #expect(viewState.correctCount == 1)
    }

    @Test func 間違えると正解数は増えず正しい答えがわかる() {
        let viewState = makeStartedViewState()
        answer(11, on: viewState)
        #expect(viewState.phase == .answered(isCorrect: false))
        #expect(viewState.correctCount == 0)
        #expect(viewState.correctAnswer == 10)
    }

    @Test func 答えた後は入力を変えられない() {
        let viewState = makeStartedViewState()
        answer(10, on: viewState)
        viewState.appendDigit(5)
        viewState.deleteLastDigit()
        viewState.submit()
        #expect(viewState.input == "10")
        #expect(viewState.correctCount == 1)
    }

    @Test func 次へ進むと次の問題が出て入力が空になる() {
        let viewState = makeStartedViewState()
        answer(10, on: viewState)
        viewState.next()
        #expect(viewState.currentProblem == ArithmeticProblem(left: 9, right: 2, operation: .addition))
        #expect(viewState.progressText == "2 / 3")
        #expect(viewState.phase == .answering)
        #expect(viewState.input.isEmpty)
    }

    @Test func 答える前は次へ進めない() {
        let viewState = makeStartedViewState()
        viewState.next()
        #expect(viewState.progressText == "1 / 3")
    }

    @Test func 最後の問題の後は終了になる() {
        let viewState = makeStartedViewState()
        for number in [10, 99, 12] {
            answer(number, on: viewState)
            viewState.next()
        }
        #expect(viewState.phase == .finished)
        #expect(viewState.correctCount == 2)
        #expect(viewState.problemCount == 3)
    }

    @Test func もう一度始めると最初の状態に戻る() {
        let viewState = makeStartedViewState()
        for number in [10, 11, 12] {
            answer(number, on: viewState)
            viewState.next()
        }
        viewState.start()
        #expect(viewState.phase == .answering)
        #expect(viewState.correctCount == 0)
        #expect(viewState.progressText == "1 / 3")
    }

    @Test func 開始済みなら画面の再表示でやり直しにならない() {
        let viewState = makeStartedViewState()
        answer(10, on: viewState)
        viewState.next()
        viewState.startIfNeeded()
        #expect(viewState.progressText == "2 / 3")
        #expect(viewState.correctCount == 1)
    }

    /// 9+1, 13-7, 7-7 を持つサービスで、引き算の ViewState を開始済みで返す。
    private func makeStartedSubtractionViewState() -> PracticeViewState {
        let problems = [
            ArithmeticProblem(left: 9, right: 1, operation: .addition),
            ArithmeticProblem(left: 13, right: 7, operation: .subtraction),
            ArithmeticProblem(left: 7, right: 7, operation: .subtraction),
        ]
        let viewState = PracticeViewState(operation: .subtraction, service: MockArithmeticService(problems: problems), recordStore: recordStore, soundService: soundService,
            walletStore: walletStore)
        viewState.startIfNeeded()
        return viewState
    }

    @Test func 引き算で始めると引き算の問題だけが出る() {
        let viewState = makeStartedSubtractionViewState()
        #expect(viewState.currentProblem == ArithmeticProblem(left: 13, right: 7, operation: .subtraction))
        #expect(viewState.problemCount == 2)
    }

    @Test func 引き算の式は記号がマイナスになる() {
        let viewState = makeStartedSubtractionViewState()
        #expect(viewState.expressionText == "13 − 7 = ?")
    }

    @Test func 答えが0の引き算に正解できる() {
        let viewState = makeStartedSubtractionViewState()
        answer(6, on: viewState)
        viewState.next()
        answer(0, on: viewState)
        #expect(viewState.phase == .answered(isCorrect: true))
        #expect(viewState.correctCount == 2)
    }

    /// 9+1, 7×8 を持つサービスで、掛け算の ViewState を開始済みで返す。
    private func makeStartedMultiplicationViewState() -> PracticeViewState {
        let problems = [
            ArithmeticProblem(left: 9, right: 1, operation: .addition),
            ArithmeticProblem(left: 7, right: 8, operation: .multiplication),
        ]
        let viewState = PracticeViewState(operation: .multiplication, service: MockArithmeticService(problems: problems), recordStore: recordStore, soundService: soundService,
            walletStore: walletStore)
        viewState.startIfNeeded()
        return viewState
    }

    @Test func 掛け算で始めると掛け算の問題だけが出る() {
        let viewState = makeStartedMultiplicationViewState()
        #expect(viewState.currentProblem == ArithmeticProblem(left: 7, right: 8, operation: .multiplication))
        #expect(viewState.problemCount == 1)
    }

    @Test func 掛け算の式は記号が掛けるになる() {
        let viewState = makeStartedMultiplicationViewState()
        #expect(viewState.expressionText == "7 × 8 = ?")
    }

    @Test func 正しく答えるとその問題が正解として記録される() {
        let viewState = makeStartedViewState()
        answer(10, on: viewState)
        let problem = ArithmeticProblem(left: 9, right: 1, operation: .addition)
        #expect(recordStore.records == [ProblemRecord(problem: problem, attemptCount: 1, correctCount: 1)])
    }

    @Test func 間違えるとその問題が不正解として記録される() {
        let viewState = makeStartedViewState()
        answer(11, on: viewState)
        let problem = ArithmeticProblem(left: 9, right: 1, operation: .addition)
        #expect(recordStore.records == [ProblemRecord(problem: problem, attemptCount: 1, correctCount: 0)])
    }

    @Test func 入力が空のまま答えても記録されない() {
        let viewState = makeStartedViewState()
        viewState.submit()
        #expect(recordStore.records.isEmpty)
    }

    @Test func 答えた後にもう一度答えても記録は増えない() {
        let viewState = makeStartedViewState()
        answer(10, on: viewState)
        viewState.submit()
        #expect(recordStore.records.map(\.attemptCount) == [1])
    }

    /// 9+1, 56÷7 を持つサービスで、割り算の ViewState を開始済みで返す。
    private func makeStartedDivisionViewState() -> PracticeViewState {
        let problems = [
            ArithmeticProblem(left: 9, right: 1, operation: .addition),
            ArithmeticProblem(left: 56, right: 7, operation: .division),
        ]
        let viewState = PracticeViewState(operation: .division, service: MockArithmeticService(problems: problems), recordStore: recordStore, soundService: soundService,
            walletStore: walletStore)
        viewState.startIfNeeded()
        return viewState
    }

    @Test func 割り算で始めると割り算の問題だけが出る() {
        let viewState = makeStartedDivisionViewState()
        #expect(viewState.currentProblem == ArithmeticProblem(left: 56, right: 7, operation: .division))
        #expect(viewState.problemCount == 1)
    }

    @Test func 割り算の式は記号が割るになる() {
        let viewState = makeStartedDivisionViewState()
        #expect(viewState.expressionText == "56 ÷ 7 = ?")
    }

    @Test func 割り算に正しく答えると正解になる() {
        let viewState = makeStartedDivisionViewState()
        answer(8, on: viewState)
        #expect(viewState.phase == .answered(isCorrect: true))
    }

    @Test func 正しく答えると正解の音が1回鳴る() {
        let viewState = makeStartedViewState()
        answer(10, on: viewState)
        #expect(soundService.played == [.correct])
    }

    @Test func 間違えると不正解の音が1回鳴る() {
        let viewState = makeStartedViewState()
        answer(11, on: viewState)
        #expect(soundService.played == [.incorrect])
    }

    @Test func 入力が空のまま答えても音は鳴らない() {
        let viewState = makeStartedViewState()
        viewState.submit()
        #expect(soundService.played.isEmpty)
    }

    @Test func 答えた後にもう一度答えても次へ進んでも音は増えない() {
        let viewState = makeStartedViewState()
        answer(10, on: viewState)
        viewState.submit()
        viewState.next()
        #expect(soundService.played == [.correct])
    }

    // MARK: - 結果

    /// 9+1, 9+2, 9+3 を出題する ViewState を、指定した Store で開始済みで返す。
    private func makeStartedViewState(store: PracticeRecordStore) -> PracticeViewState {
        let problems = (1...3).map { ArithmeticProblem(left: 9, right: $0, operation: .addition) }
        let viewState = PracticeViewState(
            operation: .addition,
            service: MockArithmeticService(problems: problems),
            recordStore: store,
            soundService: soundService,
            walletStore: walletStore
        )
        viewState.startIfNeeded()
        return viewState
    }

    /// 正解を `count` 回分ためた記録(1回 10)を持つ Store。
    private func storeWithSavedCorrect(_ count: Int) -> PracticeRecordStore {
        let problem = ArithmeticProblem(left: 7, right: 8, operation: .multiplication)
        let records = [ProblemRecord(problem: problem, attemptCount: count, correctCount: count)]
        return PracticeRecordStore(service: MockPracticeRecordService(records: records))
    }

    /// 3問に順に答えて、学習を終える。
    private func finish(_ viewState: PracticeViewState, answers: [Int]) {
        for number in answers {
            answer(number, on: viewState)
            viewState.next()
        }
    }

    @Test func 結果に正解の数と問題の数ともらった経験値が入る() {
        let viewState = makeStartedViewState(store: storeWithSavedCorrect(3))
        finish(viewState, answers: [10, 11, 0])
        #expect(viewState.phase == .finished)
        #expect(viewState.result.correctCount == 2)
        #expect(viewState.result.problemCount == 3)
        #expect(viewState.result.gainedExperience == 22)
    }

    @Test func 間違えた問題が出題順に正しい答えと一緒に入る() {
        let viewState = makeStartedViewState(store: storeWithSavedCorrect(0))
        finish(viewState, answers: [0, 11, 0])
        #expect(viewState.result.mistakes == [
            PracticeMistake(problem: ArithmeticProblem(left: 9, right: 1, operation: .addition), correctAnswer: 10),
            PracticeMistake(problem: ArithmeticProblem(left: 9, right: 3, operation: .addition), correctAnswer: 12),
        ])
    }

    @Test func 全問正解なら間違えた問題は空になる() {
        let viewState = makeStartedViewState(store: storeWithSavedCorrect(0))
        finish(viewState, answers: [10, 11, 12])
        #expect(viewState.result.mistakes.isEmpty)
    }

    @Test func レベルの境を越えると始めと終わりのレベルが変わる() {
        let viewState = makeStartedViewState(store: storeWithSavedCorrect(9))
        finish(viewState, answers: [10, 11, 12])
        #expect(viewState.result.levelStatusBefore.level == 1)
        #expect(viewState.result.levelStatus.level == 2)
        #expect(viewState.result.levelStatus.totalExperience == 120)
        #expect(viewState.result.levelStatusBefore == LevelStatus(level: 1, totalExperience: 90, experienceInLevel: 90, experienceToNextLevel: 10))
    }

    // MARK: - レベルアップの音

    @Test func レベルが上がった学習ではレベルアップの音が一度だけ鳴る() {
        let viewState = makeStartedViewState(store: storeWithSavedCorrect(9))
        finish(viewState, answers: [10, 11, 12])
        #expect(!soundService.played.contains(.levelUp))
        viewState.playLevelUpSound()
        viewState.playLevelUpSound()
        #expect(soundService.played.filter { $0 == .levelUp }.count == 1)
    }

    @Test func レベルが上がっていなければレベルアップの音は鳴らない() {
        let viewState = makeStartedViewState(store: storeWithSavedCorrect(3))
        finish(viewState, answers: [10, 11, 12])
        viewState.playLevelUpSound()
        #expect(!soundService.played.contains(.levelUp))
    }

    @Test func もう一度始めてまた上がるとまた鳴る() {
        let store = PracticeRecordStore(service: MockPracticeRecordService(), experienceService: MockExperienceService())
        let viewState = makeStartedViewState(store: store)
        finish(viewState, answers: [10, 11, 12])
        viewState.playLevelUpSound()
        viewState.start()
        viewState.playLevelUpSound()
        #expect(soundService.played.filter { $0 == .levelUp }.count == 1)
        finish(viewState, answers: [10, 11, 12])
        viewState.playLevelUpSound()
        #expect(soundService.played.filter { $0 == .levelUp }.count == 2)
    }

    @Test func レベルが上がらなければ始めと終わりのレベルは同じになる() {
        let viewState = makeStartedViewState(store: storeWithSavedCorrect(3))
        finish(viewState, answers: [10, 11, 12])
        #expect(viewState.result.levelStatusBefore.level == 1)
        #expect(viewState.result.levelStatus.level == 1)
    }

    @Test func 一度に二つ以上上がっても始めと終わりのレベルが入る() {
        let store = PracticeRecordStore(service: MockPracticeRecordService(), experienceService: MockExperienceService())
        let viewState = makeStartedViewState(store: store)
        finish(viewState, answers: [10, 11, 12])
        #expect(viewState.result.levelStatusBefore.level == 1)
        #expect(viewState.result.levelStatus.level == 4)
    }

    @Test func 今日の目標に届くとその分の経験値ももらえる() {
        let today = Calendar.current.startOfDay(for: Date())
        let service = MockPracticeRecordService(dailyRecords: [DailyRecord(day: today, attemptCount: 19, correctCount: 0)])
        let viewState = makeStartedViewState(store: PracticeRecordStore(service: service))
        answer(0, on: viewState)
        #expect(viewState.result.gainedExperience == 52)
    }

    @Test func もう一度始めると結果を数え直す() {
        let viewState = makeStartedViewState(store: storeWithSavedCorrect(9))
        finish(viewState, answers: [10, 0, 12])
        viewState.start()
        #expect(viewState.result.gainedExperience == 0)
        #expect(viewState.result.mistakes.isEmpty)
        #expect(viewState.result.levelStatusBefore.level == 2)
    }

    // MARK: - ゴールド

    @Test func 最後まで進むと正解の数に応じたゴールドをもらえる() {
        let viewState = makeStartedViewState()
        finish(viewState, answers: [10, 11, 0])
        #expect(viewState.result.gainedGold == 2)
        #expect(viewState.result.goldBalance == 102)
        #expect(walletService.gold == 102)
    }

    @Test func 全問正解ならボーナスも付く() {
        let viewState = makeStartedViewState()
        finish(viewState, answers: [10, 11, 12])
        #expect(viewState.result.gainedGold == 8)
        #expect(walletService.gold == 108)
    }

    @Test func 最後まで進む前はゴールドをもらえない() {
        let viewState = makeStartedViewState()
        answer(10, on: viewState)
        viewState.next()
        answer(11, on: viewState)
        viewState.next()
        answer(12, on: viewState)
        #expect(viewState.result.gainedGold == 0)
        #expect(walletService.gold == 100)
    }

    @Test func 結果を何度読んでも次へを押し直してもゴールドは増えない() {
        let viewState = makeStartedViewState()
        finish(viewState, answers: [10, 11, 12])
        _ = viewState.result
        viewState.next()
        #expect(viewState.result.gainedGold == 8)
        #expect(walletService.gold == 108)
    }

    @Test func もう一度始めて終えるとまたもらえる() {
        let viewState = makeStartedViewState()
        finish(viewState, answers: [10, 11, 12])
        viewState.start()
        #expect(viewState.result.gainedGold == 0)
        finish(viewState, answers: [10, 0, 0])
        #expect(viewState.result.gainedGold == 1)
        #expect(walletService.gold == 109)
    }

    @Test func ゴールドの保存に失敗しても結果は出る() {
        let viewState = makeStartedViewState()
        walletService.shouldFail = true
        finish(viewState, answers: [10, 11, 12])
        #expect(viewState.phase == .finished)
        #expect(viewState.result.gainedGold == 0)
        #expect(viewState.result.correctCount == 3)
    }

    // MARK: - 進み具合

    @Test func 進み具合は答えた問題の割合になる() {
        let viewState = makeStartedViewState()
        #expect(viewState.progressFraction == 0)
        answer(10, on: viewState)
        #expect(abs(viewState.progressFraction - 1.0 / 3.0) < 0.0001)
        viewState.next()
        #expect(abs(viewState.progressFraction - 1.0 / 3.0) < 0.0001)
        answer(11, on: viewState)
        viewState.next()
        answer(12, on: viewState)
        viewState.next()
        #expect(viewState.progressFraction == 1)
    }

    // MARK: - EXPブースト

    @Test func ブーストなしなら経験値はふだんどおりで印は付かない() {
        let viewState = makeStartedViewState()
        finish(viewState, answers: [10, 11, 0])
        #expect(viewState.result.gainedExperience == 22)
        #expect(!viewState.result.isExperienceBoosted)
    }

    @Test func ブースト中に答えると経験値が増え結果に印が付く() {
        walletStore.use(.expBoost)
        let viewState = makeStartedViewState()
        finish(viewState, answers: [10, 11, 0])
        #expect(viewState.result.gainedExperience == 33)
        #expect(viewState.result.isExperienceBoosted)
    }

    @Test func 途中でブーストを使うとその後の答えだけ増える() {
        let viewState = makeStartedViewState()
        answer(10, on: viewState)
        viewState.next()
        #expect(!viewState.result.isExperienceBoosted)
        walletStore.use(.expBoost)
        finish(viewState, answers: [11, 12])
        #expect(viewState.result.gainedExperience == 40)
        #expect(viewState.result.isExperienceBoosted)
    }

    @Test func ブーストなしでもう一度始めると印が戻る() {
        var now = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 3, hour: 10))!
        let walletStore = WalletStore(service: MockWalletService(ownedCounts: [.expBoost: 1]), now: { now })
        walletStore.use(.expBoost)
        let problems = (1...3).map { ArithmeticProblem(left: 9, right: $0, operation: .addition) }
        let viewState = PracticeViewState(
            operation: .addition,
            service: MockArithmeticService(problems: problems),
            recordStore: recordStore,
            soundService: soundService,
            walletStore: walletStore
        )
        viewState.startIfNeeded()
        finish(viewState, answers: [10, 11, 12])
        #expect(viewState.result.isExperienceBoosted)
        now = now.addingTimeInterval(24 * 60 * 60)
        viewState.start()
        finish(viewState, answers: [10, 11, 12])
        #expect(!viewState.result.isExperienceBoosted)
    }
}
