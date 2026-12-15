import SwiftUI

/// 金色のアイコンを付けた、ゴールドの表示。
struct GoldLabel: View {
    let text: String

    var body: some View {
        Label {
            Text(text)
        } icon: {
            Image(systemName: "g.circle.fill")
                .foregroundStyle(Color.streakGold)
        }
    }
}

#Preview {
    GoldLabel(text: "ゴールド +13")
}
