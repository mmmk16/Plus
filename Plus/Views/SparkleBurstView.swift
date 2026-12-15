import SwiftUI

/// 中心から外へ一度だけ散って消える、きらめき。レベルアップの星のまわりに出す。
struct SparkleBurstView: View {
    /// きらめきの数。
    private static let count = 8
    /// 散りきったときの、中心からの距離。
    private static let radius: CGFloat = 68

    @State private var hasBurst = false

    var body: some View {
        ZStack {
            ForEach(0..<Self.count, id: \.self) { index in
                let angle = Double(index) / Double(Self.count) * 2 * .pi
                let distance = hasBurst ? Self.radius : 10
                Image(systemName: "sparkle")
                    .font(.system(size: index.isMultiple(of: 2) ? 18 : 12))
                    .foregroundStyle(Color.streakGold)
                    .scaleEffect(hasBurst ? 1.2 : 0.4)
                    .offset(x: cos(angle) * distance, y: sin(angle) * distance)
                    .opacity(hasBurst ? 0 : 1)
            }
        }
        .accessibilityHidden(true)
        .onAppear {
            withAnimation(.easeOut(duration: 0.8).delay(0.15)) { hasBurst = true }
        }
    }
}

#Preview {
    SparkleBurstView()
}
