import SwiftUI

/// 計算を1問ずつ解く学習画面。
struct PracticeView: View {
    @State private var viewState: PracticeViewState
    private let onGoHome: () -> Void
    /// 式の文字の大きさ。文字サイズの設定に合わせて大きくなる。
    @ScaledMetric(relativeTo: .largeTitle) private var expressionFontSize: CGFloat = 56

    init(
        operation: ArithmeticOperation,
        recordStore: PracticeRecordStore,
        soundService: any SoundEffectServiceProtocol,
        walletStore: WalletStore,
        onGoHome: @escaping () -> Void
    ) {
        _viewState = State(initialValue: PracticeViewState(
            operation: operation,
            service: ArithmeticService(),
            recordStore: recordStore,
            soundService: soundService,
            walletStore: walletStore
        ))
        self.onGoHome = onGoHome
    }

    var body: some View {
        // 開始前は中身が空になる。Group だと空のときに .task が実行されず、出題が始まらない。
        ZStack {
            if viewState.phase == .finished {
                PracticeResultView(
                    result: viewState.result,
                    onLevelUp: { viewState.playLevelUpSound() },
                    onRetry: { viewState.start() },
                    onGoHome: onGoHome
                )
                    .transition(.opacity)
            } else if viewState.currentProblem != nil {
                practice
                    .transition(.opacity)
            }
        }
        // 学習と結果は、フェードで切り替える。
        .animation(.easeInOut(duration: 0.3), value: viewState.phase == .finished)
        .navigationBarTitleDisplayMode(.inline)
        .task { viewState.startIfNeeded() }
    }

    private var practice: some View {
        VStack(spacing: 16) {
            VStack(spacing: 8) {
                Text(viewState.progressText)
                    .font(.headline)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
                ProgressView(value: viewState.progressFraction)
                    .animation(.easeOut(duration: 0.3), value: viewState.progressFraction)
                    .accessibilityHidden(true)
            }
            Spacer()
            feedback
                .font(.title2.weight(.semibold))
            Text(viewState.expressionText)
                .font(.system(size: expressionFontSize, weight: .bold, design: .rounded))
                .monospacedDigit()
                .minimumScaleFactor(0.5)
                .lineLimit(1)
            Spacer()
            NumberPadView(onDigit: { viewState.appendDigit($0) }, onDelete: { viewState.deleteLastDigit() })
                .disabled(viewState.phase != .answering)
            primaryButton
        }
        .padding()
        .frame(maxWidth: 420)
    }

    /// 式の上に出す正誤の表示。答える前から透明のまま場所を取り、答えた後に画面が動かないようにする。
    private var feedback: some View {
        ZStack {
            feedbackLabel("正解", systemImage: "checkmark.circle.fill", isVisible: viewState.phase == .answered(isCorrect: true))
                .foregroundStyle(.green)
            feedbackLabel(
                "答えは \(viewState.correctAnswer ?? 0)",
                systemImage: "xmark.circle.fill",
                isVisible: viewState.phase == .answered(isCorrect: false)
            )
            .foregroundStyle(.red)
        }
    }

    private func feedbackLabel(_ title: String, systemImage: String, isVisible: Bool) -> some View {
        Label(title, systemImage: systemImage)
            .bounceEffect(value: isVisible)
            .opacity(isVisible ? 1 : 0)
            .accessibilityHidden(!isVisible)
    }

    /// 答える前は「答える」、答えた後は「次へ」になるボタン。
    private var primaryButton: some View {
        Group {
            if viewState.phase == .answering {
                Button { viewState.submit() } label: { primaryLabel("答える") }
                    .disabled(!viewState.canSubmit)
            } else {
                Button { viewState.next() } label: { primaryLabel("次へ") }
            }
        }
        .buttonStyle(.borderedProminent)
    }

    private func primaryLabel(_ title: String) -> some View {
        Text(title)
            .font(.title3.weight(.semibold))
            .frame(maxWidth: .infinity, minHeight: 44)
    }
}

#Preview {
    NavigationStack {
        PracticeView(operation: .subtraction, recordStore: .inMemory, soundService: SoundEffectService(), walletStore: .inMemory, onGoHome: {})
    }
}
