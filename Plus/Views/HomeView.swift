import SwiftUI

/// レベルとゴールド、今日の目標、達成した日のカレンダー、学習記録を見るホーム画面。ここから問題を解く画面に進む。
///
/// 写真を設定しているときは、レベルの下に写真パネルを出す。
struct HomeView: View {
    @Environment(\.practiceRecordStore) private var recordStore
    @Environment(\.homePhotoStore) private var photoStore
    @Environment(\.walletStore) private var walletStore
    @Environment(\.scenePhase) private var scenePhase
    @State private var path: [HomeRoute] = []
    /// 効果音。音を読み込むのは一度だけにして、学習画面に渡す。
    @State private var soundService = SoundEffectService()
    /// カレンダーに出す月。今月から何か月ずらすか(0 が今月、-1 が先月)。
    @State private var calendarMonthOffset = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// ホームに出している値。学習中は変えず、ホームに戻ったときに最新の値へ動かして更新する。
    @State private var shownValues: HomeValues?

    var body: some View {
        NavigationStack(path: $path) {
            List {
                Section {
                    LevelView(status: values.level, isBoosted: walletStore.isExperienceBoosted)
                    LabeledContent {
                        Text("\(values.gold)")
                            .fontWeight(.semibold)
                            .foregroundStyle(.primary)
                            .monospacedDigit()
                            .contentTransition(.numericText(value: Double(values.gold)))
                    } label: {
                        GoldLabel(text: "ゴールド")
                    }
                }
                if let image = photoStore.image {
                    Section {
                        HomePhotoPanelView(image: image)
                            .listRowInsets(EdgeInsets())
                    }
                }
                Section {
                    DailyGoalView(status: values.goal, streak: values.streak)
                }
                Section {
                    GoalCalendarView(
                        month: recordStore.calendarMonth(monthOffset: calendarMonthOffset),
                        onPrevious: { moveCalendar(by: -1) },
                        onNext: { moveCalendar(by: 1) }
                    )
                }
                Section("記録") {
                    ForEach(recordStore.summaries, id: \.operation) { summary in
                        NavigationLink(value: HomeRoute.recordDetail(summary.operation)) {
                            LabeledContent {
                                RecordCountText(attemptCount: summary.attemptCount, correctCount: summary.correctCount)
                            } label: {
                                Label(summary.operation.title, systemImage: summary.operation.systemImage)
                            }
                        }
                    }
                }
                if let errorMessage = recordStore.errorMessage ?? walletStore.errorMessage {
                    Section {
                        Label(errorMessage, systemImage: "exclamationmark.triangle")
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("ホーム")
            .safeAreaInset(edge: .bottom) {
                startButton
            }
            .navigationDestination(for: HomeRoute.self) { route in
                destination(for: route)
            }
            .onChange(of: scenePhase) {
                // 日付が変わっている場合に、今日の目標を数え直す。
                if scenePhase == .active { recordStore.reload() }
            }
            .onAppear {
                if shownValues == nil { shownValues = latestValues }
            }
            .onChange(of: path.isEmpty) {
                // 画面が戻りきってから動かす。
                if path.isEmpty { showLatestValues(delay: 0.35) }
            }
            .onChange(of: latestValues) {
                if path.isEmpty { showLatestValues(delay: 0) }
            }
        }
    }

    /// Store から求めた最新の値。
    private var latestValues: HomeValues {
        HomeValues(
            goal: recordStore.dailyGoalStatus,
            streak: recordStore.streakProgress,
            level: recordStore.levelStatus,
            gold: walletStore.gold
        )
    }

    /// 画面に出す値。
    private var values: HomeValues {
        shownValues ?? latestValues
    }

    /// 出している値を、最新の値へ動かして更新する。「視差効果を減らす」が有効なら、すぐに切り替える。
    private func showLatestValues(delay: TimeInterval) {
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.8).delay(delay)) {
            shownValues = latestValues
        }
    }

    /// カレンダーの月を、フェードで切り替える。
    private func moveCalendar(by months: Int) {
        withAnimation(.easeInOut(duration: 0.25)) {
            calendarMonthOffset += months
        }
    }

    private var startButton: some View {
        Button {
            path.append(.operationSelection)
        } label: {
            Text("問題をみる")
                .font(.title3.weight(.semibold))
                .frame(maxWidth: .infinity, minHeight: 44)
        }
        .buttonStyle(.borderedProminent)
        .padding()
    }

    @ViewBuilder
    private func destination(for route: HomeRoute) -> some View {
        switch route {
        case .operationSelection:
            OperationSelectionView()
        case .practice(let operation):
            PracticeView(operation: operation, recordStore: recordStore, soundService: soundService, walletStore: walletStore, onGoHome: { path.removeAll() })
                .navigationTitle(operation.title)
        case .recordDetail(let operation):
            RecordDetailView(operation: operation)
        }
    }
}

/// ホームで、動かして更新する値のまとまり。
private struct HomeValues: Equatable {
    let goal: DailyGoalStatus
    let streak: StreakProgress
    let level: LevelStatus
    let gold: Int
}

#Preview {
    HomeView()
}
