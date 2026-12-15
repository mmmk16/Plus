import SwiftUI

/// 「5回中 3回正解」のような、解いた回数と正解した回数の表示。
struct RecordCountText: View {
    let attemptCount: Int
    let correctCount: Int

    var body: some View {
        if attemptCount == 0 {
            Text("まだ解いていません")
        } else {
            Text("\(attemptCount)回中 \(correctCount)回正解")
                .monospacedDigit()
        }
    }
}

#Preview {
    RecordCountText(attemptCount: 5, correctCount: 3)
}
