import SwiftUI

extension View {
    /// `value` が変わったときに、中の SF Symbols を一度だけ弾ませる。「視差効果を減らす」が有効なら動かさない。
    func bounceEffect<Value: Hashable>(value: Value) -> some View {
        modifier(BounceEffectModifier(value: value))
    }
}

private struct BounceEffectModifier<Value: Hashable>: ViewModifier {
    let value: Value
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        // 動きを減らすときは、変わらない値を渡して弾ませない。
        content.symbolEffect(.bounce, value: reduceMotion ? AnyHashable(0) : AnyHashable(value))
    }
}
