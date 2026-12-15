import Observation

/// 計算の学習画面の状態。出題、答えの入力、正誤、正解数を管理し、答えるたびに記録して(EXPブースト中なら経験値を増やして)効果音を鳴らし、最後まで進むとゴールドをもらい、結果をまとめる。
@MainActor @Observable
final class PracticeViewState {
    /// 学習の進み具合。
    enum Phase: Equatable {
        /// 答えを入力している。
        case answering
        /// 答え終わり、正誤を表示している。
        case answered(isCorrect: Bool)
        /// すべての問題を解き終えた。
        case finished
    }

    /// 1回の学習で出題する数。
    private static let sessionLength = 10
    /// 入力できる答えの桁数。
    private static let maxInputLength = 2

    private let operation: ArithmeticOperation
    private let service: any ArithmeticServiceProtocol
    private let recordStore: PracticeRecordStore
    private let soundService: any SoundEffectServiceProtocol
    private let walletStore: WalletStore
    private var problems: [ArithmeticProblem] = []
    private var currentIndex = 0
    /// 学習を始めたときのレベルの状態。
    private var startLevelStatus: LevelStatus
    /// 今回の学習で間違えた問題。
    private var mistakes: [PracticeMistake] = []
    /// 今回の学習でもらったゴールド。
    private var gainedGold = 0
    /// 今回の学習に、EXPブーストの効いた答えがあったか。
    private var hasBoostedAnswer = false
    /// 今回の学習で、レベルアップの音を鳴らしたか。
    private var hasPlayedLevelUpSound = false

    private(set) var input = ""
    private(set) var correctCount = 0
    private(set) var phase: Phase = .answering

    init(
        operation: ArithmeticOperation,
        service: any ArithmeticServiceProtocol,
        recordStore: PracticeRecordStore,
        soundService: any SoundEffectServiceProtocol,
        walletStore: WalletStore
    ) {
        self.operation = operation
        self.service = service
        self.recordStore = recordStore
        self.soundService = soundService
        self.walletStore = walletStore
        startLevelStatus = recordStore.levelStatus
    }

    /// 今回の学習で出題する問題の数。
    var problemCount: Int { problems.count }

    /// いま出題している問題。開始前は `nil`。
    var currentProblem: ArithmeticProblem? {
        problems.indices.contains(currentIndex) ? problems[currentIndex] : nil
    }

    /// いま出題している問題の正しい答え。
    var correctAnswer: Int? {
        currentProblem.map(service.answer(for:))
    }

    /// 「9 + 4 = ?」のような式の表示。答えの位置には入力中の数字を出す。
    var expressionText: String {
        guard let problem = currentProblem else { return "" }
        return "\(problem.left) \(problem.operation.symbol) \(problem.right) = \(input.isEmpty ? "?" : input)"
    }

    /// 入力した答えを確定できるか。
    var canSubmit: Bool {
        phase == .answering && !input.isEmpty
    }

    /// 今回の学習の結果。もらった経験値は、始めたときからの増えた分。
    var result: PracticeResult {
        let levelStatus = recordStore.levelStatus
        return PracticeResult(
            correctCount: correctCount,
            problemCount: problems.count,
            gainedExperience: levelStatus.totalExperience - startLevelStatus.totalExperience,
            isExperienceBoosted: hasBoostedAnswer,
            gainedGold: gainedGold,
            goldBalance: walletStore.gold,
            levelStatusBefore: startLevelStatus,
            levelStatus: levelStatus,
            mistakes: mistakes
        )
    }

    /// 「3 / 10」のような進み具合の表示。
    var progressText: String {
        "\(currentIndex + 1) / \(problems.count)"
    }

    /// 進み具合(0〜1)。答えた問題の数を、問題の数で割ったもの。
    var progressFraction: Double {
        guard !problems.isEmpty else { return 0 }
        let answeredCount = switch phase {
        case .answering: currentIndex
        case .answered: currentIndex + 1
        case .finished: problems.count
        }
        return Double(answeredCount) / Double(problems.count)
    }

    /// まだ始めていなければ学習を始める。画面の表示時に呼ぶ。
    func startIfNeeded() {
        if problems.isEmpty { start() }
    }

    /// 新しい問題で学習を最初から始める。
    func start() {
        problems = service.makeProblems(for: operation, count: Self.sessionLength)
        currentIndex = 0
        input = ""
        correctCount = 0
        phase = .answering
        startLevelStatus = recordStore.levelStatus
        mistakes = []
        gainedGold = 0
        hasBoostedAnswer = false
        hasPlayedLevelUpSound = false
    }

    /// 今回の学習でレベルが上がっていれば、レベルアップの音を鳴らす。1回の学習で鳴るのは1回だけ。
    func playLevelUpSound() {
        guard !hasPlayedLevelUpSound, recordStore.levelStatus.level > startLevelStatus.level else { return }
        hasPlayedLevelUpSound = true
        soundService.play(.levelUp)
    }

    /// 答えの末尾に数字を足す。
    func appendDigit(_ digit: Int) {
        guard phase == .answering, input.count < Self.maxInputLength else { return }
        input.append(String(digit))
    }

    /// 答えの末尾を一文字消す。
    func deleteLastDigit() {
        guard phase == .answering, !input.isEmpty else { return }
        input.removeLast()
    }

    /// 入力した答えの正誤を判定し、記録して、正誤に合わせた音を鳴らす。
    func submit() {
        guard phase == .answering, let problem = currentProblem, let answer = Int(input) else { return }
        let isCorrect = service.isCorrect(answer, for: problem)
        if isCorrect {
            correctCount += 1
        } else {
            mistakes.append(PracticeMistake(problem: problem, correctAnswer: service.answer(for: problem)))
        }
        // ブーストは学習の途中でも使えるので、答えるたびに確かめる。
        let isBoosted = walletStore.isExperienceBoosted
        if isBoosted { hasBoostedAnswer = true }
        recordStore.record(problem, isCorrect: isCorrect, isBoosted: isBoosted)
        soundService.play(isCorrect ? .correct : .incorrect)
        phase = .answered(isCorrect: isCorrect)
    }

    /// 次の問題へ進む。最後の問題の後は、ゴールドをもらって終了する。
    func next() {
        guard case .answered = phase else { return }
        if currentIndex + 1 < problems.count {
            currentIndex += 1
            input = ""
            phase = .answering
        } else {
            gainedGold = walletStore.earnReward(correctCount: correctCount, problemCount: problems.count)
            phase = .finished
        }
    }
}
