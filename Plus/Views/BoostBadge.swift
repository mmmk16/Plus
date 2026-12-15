import SwiftUI

/// EXPブーストが効いていることを示す印。色だけでなく、アイコンと文字で伝える。
struct BoostBadge: View {
    var body: some View {
        Label(ShopItem.expBoost.activeTitle, systemImage: ShopItem.expBoost.systemImage)
            .font(.caption.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(.indigo, in: Capsule())
    }
}

#Preview {
    BoostBadge()
}
