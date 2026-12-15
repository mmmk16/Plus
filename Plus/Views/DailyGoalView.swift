import SwiftUI

/// 今日の目標の進み具合を輪っかで、連続で達成している日数を数字と段階のアイコンで見せる。
struct DailyGoalView: View {
    let status: DailyGoalStatus
    let streak: StreakProgress

    var body: some View {
        HStack(spacing: 20) {
            ring
            VStack(alignment: .leading, spacing: 8) {
                Text("今日の目標")
                    .font(.headline)
                if status.isAchieved {
                    Label("目標達成", systemImage: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                        .transition(.scale.combined(with: .opacity))
                } else {
                    Text("あと\(status.goal - status.solvedToday)問")
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                        .contentTransition(.numericText(value: Double(status.goal - status.solvedToday)))
                }
                streakRow
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 8)
        .accessibilityElement(children: .combine)
    }

    /// 段階のアイコンと連続日数。次の段階があれば、そこまでの日数も出す。
    private var streakRow: some View {
        HStack(spacing: 8) {
            StreakStageIconView(stage: streak.stage)
            VStack(alignment: .leading, spacing: 2) {
                Text("\(status.streakDays)日連続")
                    .fontWeight(.semibold)
                    .contentTransition(.numericText(value: Double(status.streakDays)))
                if let nextStage = streak.nextStage, let days = streak.daysUntilNextStage {
                    Text("あと\(days)日で\(nextStage.title)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    /// 進み具合の輪っか。目標に届くと一周して色が変わる。
    private var ring: some View {
        ZStack {
            Circle()
                .stroke(.quaternary, lineWidth: 12)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(status.isAchieved ? .green : .accentColor, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                .rotationEffect(.degrees(-90))
            VStack(spacing: 0) {
                Text("\(status.solvedToday)")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .contentTransition(.numericText(value: Double(status.solvedToday)))
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                Text("/ \(status.goal)問")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(16)
        }
        .frame(width: 112, height: 112)
    }

    /// 輪っかの進み具合(0〜1)。目標を超えても 1 で止める。
    private var progress: Double {
        min(1, Double(status.solvedToday) / Double(status.goal))
    }
}

#Preview("まだ0問") {
    DailyGoalView(
        status: DailyGoalStatus(solvedToday: 0, goal: 20, streakDays: 0, isAchieved: false),
        streak: StreakProgress(stage: .none, nextStage: .flame, daysUntilNextStage: 1)
    )
    .padding()
}

#Preview("全ての段階") {
    let service = DailyGoalService()
    return List(StreakStage.allCases, id: \.self) { stage in
        DailyGoalView(
            status: DailyGoalStatus(solvedToday: 26, goal: 20, streakDays: stage.minimumDays, isAchieved: true),
            streak: service.streakProgress(forStreakDays: stage.minimumDays)
        )
    }
}
