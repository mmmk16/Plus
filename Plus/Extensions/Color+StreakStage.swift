import SwiftUI
import UIKit

extension Color {
    /// 連続日数の段階を表す色。
    static func streakStage(_ stage: StreakStage) -> Color {
        switch stage {
        case .none: .secondary
        case .flame: .orange
        case .star: .blue
        case .medal: .streakBronze
        case .trophy: .streakSilver
        case .crown: .streakGold
        }
    }

    /// メダルの銅。
    static let streakBronze = Color(light: 0xA8642A, dark: 0xD08A4E)
    /// トロフィーの銀。0日の灰色と区別できるよう、青みを持たせる。
    static let streakSilver = Color(light: 0x7C8A9A, dark: 0xB8C4D0)
    /// 王冠の金。白い背景でも見えるよう、ライトでは濃くする。
    static let streakGold = Color(light: 0xC8960C, dark: 0xF2C230)
    /// 王冠のグラデーションに使う明るい金。
    static let streakGoldHighlight = Color(light: 0xEDBE2F, dark: 0xFFE27A)

    /// ライトとダークで切り替わる色を、`0xRRGGBB` の値から作る。
    private init(light: UInt32, dark: UInt32) {
        self.init(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(
                red: CGFloat((hex >> 16) & 0xFF) / 255,
                green: CGFloat((hex >> 8) & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255,
                alpha: 1
            )
        })
    }
}
