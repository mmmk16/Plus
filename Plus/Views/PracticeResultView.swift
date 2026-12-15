import SwiftUI

/// 学習を終えたときの結果画面。正解の数、レベルアップ、経験値とゴールド、間違えた問題を、1つずつ順番に見せる。
struct PracticeResultView: View {
    /// どこまで見せたか。上から順に進む。
    private enum Step: Int, Comparable {
        case hidden
        /// 正解の数。
        case score
        /// 経験値とゴールドのカード。バーは学習を始めたときの位置。
        case experience
        /// バーが伸びる。レベルが上がった回は、いっぱいまで。
        case progress
        /// レベルアップの帯が出て、音が鳴る。
        case levelUp
        /// 新しいレベルで、バーが伸び直す。
        case levelProgress
        /// 間違えた問題。
        case mistakes

        static func < (lhs: Step, rhs: Step) -> Bool { lhs.rawValue < rhs.rawValue }
    }

    let result: PracticeResult
    /// レベルアップを見せる瞬間に呼ぶ。音を鳴らすきっかけにする。
    let onLevelUp: () -> Void
    let onRetry: () -> Void
    let onGoHome: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var isVoiceOverEnabled
    @State private var step = Step.hidden
    /// 画面を押して、残りの演出を飛ばしたか。
    @State private var isSkipped = false
    /// レベルアップの帯が出たか。星を弾ませるきっかけにする。
    @State private var hasLevelUpAppeared = false
    /// ボタンを押せるか。直前の「次へ」の二度押しで結果画面を飛ばさないよう、少し待ってから押せるようにする。
    @State private var areButtonsEnabled = false
    /// 正解の数の文字の大きさ。文字サイズの設定に合わせて大きくなる。
    @ScaledMetric(relativeTo: .largeTitle) private var scoreFontSize: CGFloat = 56

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                reveal(score, at: .score)
                if didLevelUp && step >= .levelUp {
                    levelUp
                        .transition(reduceMotion ? .opacity : .scale(scale: 0.6).combined(with: .opacity))
                }
                reveal(experience, at: .experience)
                reveal(mistakes, at: .mistakes)
            }
            .padding()
            .frame(maxWidth: 420)
            .frame(maxWidth: .infinity)
        }
        // 待たせない。画面を押すと、残りを一度に出す。
        .contentShape(Rectangle())
        .onTapGesture {
            // 直前の「次へ」の二度押しでは飛ばさない。
            if areButtonsEnabled { skip() }
        }
        // ボタンは動かさず、演出が終わるのを待たずに押せるようにする。
        .safeAreaInset(edge: .bottom) { buttons.allowsHitTesting(areButtonsEnabled) }
        .task { await playSequence() }
        .task {
            try? await Task.sleep(for: .milliseconds(500))
            areButtonsEnabled = true
        }
    }

    // MARK: - 順番

    /// 見せる段階と、その前に待つ秒数。前の動きが終わってから次を始める。
    private var sequence: [(step: Step, delay: Double)] {
        var sequence: [(Step, Double)] = [(.score, 0.15), (.experience, 0.5), (.progress, 0.5)]
        if didLevelUp {
            sequence += [(.levelUp, 0.8), (.levelProgress, 0.9)]
        }
        return sequence + [(.mistakes, 0.85)]
    }

    /// 段階を順に進める。VoiceOver では、動きを待たずにすべて出す。
    private func playSequence() async {
        if isVoiceOverEnabled {
            skip()
            return
        }
        // 画面を離れて戻ったときは、見せ終えたところから続ける。
        for (next, delay) in sequence where next > step {
            // 「視差効果を減らす」のときは、動きが短いので間隔も短くする。
            guard (try? await Task.sleep(for: .seconds(reduceMotion ? delay * 0.6 : delay))) != nil, !isSkipped else { return }
            withAnimation(animation(for: next)) { step = next }
            if next == .levelUp { onLevelUp() }
        }
    }

    /// 残りの演出を飛ばして、すべて出す。レベルアップの音は、まだなら鳴らす。
    private func skip() {
        guard step < .mistakes else { return }
        isSkipped = true
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) { step = .mistakes }
        if didLevelUp { onLevelUp() }
    }

    /// その段階に進むときの動き。「視差効果を減らす」が有効なら、フェードだけにしてバーは動かさない。
    private func animation(for step: Step) -> Animation? {
        switch step {
        case .progress, .levelProgress:
            reduceMotion ? nil : .easeInOut(duration: 0.7)
        case .levelUp:
            reduceMotion ? .easeOut(duration: 0.2) : .spring(response: 0.45, dampingFraction: 0.55)
        case .hidden, .score, .experience, .mistakes:
            .easeOut(duration: reduceMotion ? 0.2 : 0.35)
        }
    }

    /// その段階になったら、下から浮かび上がらせて出す。「視差効果を減らす」が有効なら、動かさずに出す。
    private func reveal(_ content: some View, at shownStep: Step) -> some View {
        content
            .opacity(step >= shownStep ? 1 : 0)
            .offset(y: step >= shownStep || reduceMotion ? 0 : 16)
    }

    /// 今回の学習でレベルが上がったか。
    private var didLevelUp: Bool {
        result.levelStatus.level > result.levelStatusBefore.level
    }

    /// カードに出すレベルの状態。始めたときの状態から、段階に合わせて今の状態へ進める。
    private var shownLevelStatus: LevelStatus {
        let before = result.levelStatusBefore
        if step < .progress { return before }
        if didLevelUp && step == .progress {
            // 前のレベルのバーを、いっぱいにする。
            return LevelStatus(
                level: before.level,
                totalExperience: before.totalExperience + before.experienceToNextLevel,
                experienceInLevel: before.experienceInLevel + before.experienceToNextLevel,
                experienceToNextLevel: 0
            )
        }
        return result.levelStatus
    }

    private var score: some View {
        VStack(spacing: 4) {
            Text("\(result.problemCount)問中")
                .font(.title2)
                .foregroundStyle(.secondary)
            Text("\(result.correctCount)問 正解")
                .font(.system(size: scoreFontSize, weight: .bold, design: .rounded))
                .monospacedDigit()
                .minimumScaleFactor(0.5)
                .lineLimit(1)
        }
        .accessibilityElement(children: .combine)
    }

    /// レベルが上がったことの知らせ。画面の中でいちばん目立たせる。
    private var levelUp: some View {
        VStack(spacing: 8) {
            Image(systemName: "star.circle.fill")
                .font(.system(size: 56))
                .foregroundStyle(Color.streakGold)
                .bounceEffect(value: hasLevelUpAppeared)
                .background { if !reduceMotion { SparkleBurstView() } }
            Text("レベルアップ")
                .font(.title2.weight(.semibold))
            Text("レベル \(result.levelStatusBefore.level) → \(result.levelStatus.level)")
                .font(.system(.largeTitle, design: .rounded, weight: .bold))
                .monospacedDigit()
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.yellow.opacity(0.18), in: RoundedRectangle(cornerRadius: 16))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("レベルアップ、レベル \(result.levelStatusBefore.level) から \(result.levelStatus.level)")
        .onAppear { hasLevelUpAppeared = true }
    }

    /// 今回もらった経験値とゴールド、いまのレベルの進み具合。
    private var experience: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("経験値 +\(result.gainedExperience)", systemImage: "plus.circle.fill")
                .font(.title3.weight(.semibold))
                .foregroundStyle(.tint)
                .monospacedDigit()
            if result.isExperienceBoosted {
                BoostBadge()
            }
            HStack(alignment: .firstTextBaseline) {
                GoldLabel(text: "ゴールド +\(result.gainedGold)")
                    .font(.title3.weight(.semibold))
                Spacer()
                Text("いま \(result.goldBalance)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .monospacedDigit()
            Divider()
            // レベルアップの瞬間は、バーを空にしてから伸ばし直す。
            LevelView(status: shownLevelStatus, showsProgress: !(didLevelUp && step == .levelUp))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    /// 間違えた問題と正しい答え。なければ全問正解と伝える。
    @ViewBuilder
    private var mistakes: some View {
        if result.mistakes.isEmpty {
            Label("全問正解", systemImage: "checkmark.seal.fill")
                .font(.title3.weight(.semibold))
                .foregroundStyle(.green)
        } else {
            VStack(alignment: .leading, spacing: 8) {
                Text("間違えた問題")
                    .font(.headline)
                ForEach(result.mistakes, id: \.self) { mistake in
                    Text(expression(for: mistake))
                        .font(.system(.title3, design: .rounded))
                        .monospacedDigit()
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
        }
    }

    private var buttons: some View {
        VStack(spacing: 12) {
            Button(action: onRetry) { buttonLabel("もう一度") }
                .buttonStyle(.borderedProminent)
            Button(action: onGoHome) { buttonLabel("ホームに戻る") }
                .buttonStyle(.bordered)
        }
        .padding()
        .frame(maxWidth: 420)
        .frame(maxWidth: .infinity)
        .background(.bar)
    }

    private func buttonLabel(_ title: String) -> some View {
        Text(title)
            .font(.title3.weight(.semibold))
            .frame(maxWidth: .infinity, minHeight: 44)
    }

    /// 「9 + 4 = 13」のような、正しい答えを付けた式。
    private func expression(for mistake: PracticeMistake) -> String {
        let problem = mistake.problem
        return "\(problem.left) \(problem.operation.symbol) \(problem.right) = \(mistake.correctAnswer)"
    }
}

#Preview("レベルアップ・全問正解") {
    PracticeResultView(
        result: PracticeResult(
            correctCount: 10,
            problemCount: 10,
            gainedExperience: 150,
            isExperienceBoosted: true,
            gainedGold: 15,
            goldBalance: 135,
            levelStatusBefore: ExperienceService().levelStatus(forTotalExperience: 330),
            levelStatus: ExperienceService().levelStatus(forTotalExperience: 480),
            mistakes: []
        ),
        onLevelUp: {},
        onRetry: {},
        onGoHome: {}
    )
}

#Preview("間違いあり") {
    PracticeResultView(
        result: PracticeResult(
            correctCount: 8,
            problemCount: 10,
            gainedExperience: 84,
            isExperienceBoosted: false,
            gainedGold: 8,
            goldBalance: 128,
            levelStatusBefore: ExperienceService().levelStatus(forTotalExperience: 116),
            levelStatus: ExperienceService().levelStatus(forTotalExperience: 200),
            mistakes: [
                PracticeMistake(problem: ArithmeticProblem(left: 9, right: 4, operation: .addition), correctAnswer: 13),
                PracticeMistake(problem: ArithmeticProblem(left: 56, right: 7, operation: .division), correctAnswer: 8),
            ]
        ),
        onLevelUp: {},
        onRetry: {},
        onGoHome: {}
    )
}
