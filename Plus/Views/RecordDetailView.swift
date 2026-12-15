import SwiftUI

/// ある計算の種類について、問題ごとの記録を一覧する画面。
struct RecordDetailView: View {
    @Environment(\.practiceRecordStore) private var recordStore
    let operation: ArithmeticOperation

    var body: some View {
        let records = recordStore.records(for: operation)
        Group {
            if records.isEmpty {
                ContentUnavailableView("まだ記録がありません", systemImage: "list.bullet.clipboard")
            } else {
                List(records, id: \.problem) { record in
                    LabeledContent {
                        RecordCountText(attemptCount: record.attemptCount, correctCount: record.correctCount)
                    } label: {
                        Text("\(record.problem.left) \(operation.symbol) \(record.problem.right)")
                            .font(.title3.weight(.semibold))
                            .monospacedDigit()
                    }
                }
            }
        }
        .navigationTitle("\(operation.title)の記録")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        RecordDetailView(operation: .multiplication)
    }
}
