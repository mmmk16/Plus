import SwiftUI

/// 学習する計算の種類を選ぶ画面。
struct OperationSelectionView: View {
    var body: some View {
        List(ArithmeticOperation.allCases, id: \.self) { operation in
            NavigationLink(value: HomeRoute.practice(operation)) {
                Label(operation.title, systemImage: operation.systemImage)
            }
        }
        .navigationTitle("問題を選ぶ")
    }
}

#Preview {
    NavigationStack {
        OperationSelectionView()
    }
}
