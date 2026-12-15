import SwiftUI

/// 連続日数の段階を表すアイコン。段階ごとに形と色が変わり、王冠だけ金のグラデーションになる。段階が変わると一度弾む。
struct StreakStageIconView: View {
    let stage: StreakStage

    var body: some View {
        Image(systemName: stage.systemImage)
            .font(.title)
            .foregroundStyle(style)
            .contentTransition(.symbolEffect(.replace))
            .bounceEffect(value: stage)
            .frame(minWidth: 40)
            .accessibilityLabel(stage.title)
    }

    private var style: AnyShapeStyle {
        if stage == .crown {
            AnyShapeStyle(LinearGradient(
                colors: [.streakGoldHighlight, .streakGold],
                startPoint: .top,
                endPoint: .bottom
            ))
        } else {
            AnyShapeStyle(Color.streakStage(stage))
        }
    }
}

#Preview {
    HStack(spacing: 12) {
        ForEach(StreakStage.allCases, id: \.self) { stage in
            StreakStageIconView(stage: stage)
        }
    }
    .padding()
}
