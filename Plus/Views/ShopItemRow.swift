import SwiftUI

/// ショップのアイテム 1 つ分の行。名前と説明、持っている数、「買う」「使う」を出す。
struct ShopItemRow: View {
    let item: ShopItem
    let price: Int
    let count: Int
    let canBuy: Bool
    let canUse: Bool
    /// 買えないときの理由。
    let purchaseNote: String?
    /// 使えないときの理由。
    let useNote: String?
    let onBuy: () -> Void
    let onUse: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label {
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.title)
                        .font(.headline)
                    Text(item.detail)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            } icon: {
                Image(systemName: item.systemImage)
                    .foregroundStyle(.indigo)
            }
            LabeledContent("持っている数") {
                Text("\(count)")
                    .fontWeight(.semibold)
                    .foregroundStyle(.primary)
                    .monospacedDigit()
                    .contentTransition(.numericText(value: Double(count)))
            }
            HStack(spacing: 12) {
                Button(action: onBuy) {
                    GoldLabel(text: "\(price) で買う")
                        .frame(maxWidth: .infinity, minHeight: 32)
                }
                .buttonStyle(.borderedProminent)
                .disabled(!canBuy)
                .accessibilityLabel("\(price)ゴールドで買う")
                Button(action: onUse) {
                    Text("使う")
                        .frame(maxWidth: .infinity, minHeight: 32)
                }
                .buttonStyle(.bordered)
                .disabled(!canUse)
            }
            .fontWeight(.semibold)
            ForEach([purchaseNote, useNote].compactMap(\.self), id: \.self) { note in
                Text(note)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    List {
        ShopItemRow(
            item: .expBoost, price: 30, count: 1, canBuy: false, canUse: true,
            purchaseNote: "あと12ゴールドで買えます", useNote: nil, onBuy: {}, onUse: {}
        )
    }
}
