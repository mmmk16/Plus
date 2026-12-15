import SwiftUI

/// いまのレベル、これまでの経験値の合計、次のレベルまでの進み具合のバー。
struct LevelView: View {
    let status: LevelStatus
    /// バーに進み具合を出すか。`false` から `true` に変えると、バーを 0 から伸ばせる。
    var showsProgress = true
    /// EXPブーストが効いているか。効いている間は印を出す。
    var isBoosted = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Label("レベル \(status.level)", systemImage: "sparkles")
                    .font(.headline)
                    .contentTransition(.numericText(value: Double(status.level)))
                Spacer()
                Text("経験値 \(status.totalExperience)")
                    .font(.subheadline.weight(.semibold))
                    .monospacedDigit()
                    .contentTransition(.numericText(value: Double(status.totalExperience)))
            }
            ProgressView(
                value: showsProgress ? Double(status.experienceInLevel) : 0,
                total: Double(status.experienceInLevel + status.experienceToNextLevel)
            )
            Text("次のレベルまで あと\(status.experienceToNextLevel)")
                .font(.caption)
                .foregroundStyle(.secondary)
                .monospacedDigit()
                .contentTransition(.numericText(value: Double(status.experienceToNextLevel)))
            if isBoosted {
                BoostBadge()
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("レベル \(status.level)、経験値 \(status.totalExperience)、次のレベルまであと\(status.experienceToNextLevel)")
        .accessibilityValue(isBoosted ? ShopItem.expBoost.activeTitle : "")
    }
}

#Preview {
    List {
        LevelView(status: ExperienceService().levelStatus(forTotalExperience: 0))
        LevelView(status: ExperienceService().levelStatus(forTotalExperience: 1_234), isBoosted: true)
    }
}
