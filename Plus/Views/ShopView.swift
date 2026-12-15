import SwiftUI

/// ゴールドでアイテムを買い、持っているアイテムを使うショップの画面。
struct ShopView: View {
    @State private var viewState: ShopViewState
    /// 前面に戻ったときに描き直す。日付が変わってブーストが終わったことを、表示に反映するため。
    @Environment(\.scenePhase) private var scenePhase

    init(walletStore: WalletStore) {
        _viewState = State(initialValue: ShopViewState(walletStore: walletStore))
    }

    var body: some View {
        @Bindable var viewState = viewState
        NavigationStack {
            List {
                Section {
                    LabeledContent {
                        Text("\(viewState.gold)")
                            .id(scenePhase)
                            .fontWeight(.semibold)
                            .foregroundStyle(.primary)
                            .monospacedDigit()
                            .contentTransition(.numericText(value: Double(viewState.gold)))
                    } label: {
                        GoldLabel(text: "ゴールド")
                    }
                    if viewState.isExperienceBoosted {
                        BoostBadge()
                    }
                }
                Section("アイテム") {
                    ForEach(viewState.items) { item in
                        ShopItemRow(
                            item: item,
                            price: viewState.price(of: item),
                            count: viewState.count(of: item),
                            canBuy: viewState.canBuy(item),
                            canUse: viewState.canUse(item),
                            purchaseNote: viewState.purchaseNote(for: item),
                            useNote: viewState.useNote(for: item),
                            onBuy: { viewState.requestPurchase(item) },
                            onUse: { viewState.requestUse(item) }
                        )
                    }
                }
                if let errorMessage = viewState.errorMessage {
                    Section {
                        Label(errorMessage, systemImage: "exclamationmark.triangle")
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("ショップ")
            .animation(.default, value: viewState.gold)
            .alert(
                "買いますか?",
                isPresented: Binding(
                    get: { viewState.pendingPurchase != nil },
                    set: { if !$0 { viewState.pendingPurchase = nil } }
                ),
                presenting: viewState.pendingPurchase
            ) { _ in
                Button("買う") { viewState.confirmPurchase() }
                Button("やめる", role: .cancel) {}
            } message: { item in
                Text("\(item.title)を\(viewState.price(of: item))ゴールドで買います。")
            }
            .alert(
                "使いますか?",
                isPresented: Binding(
                    get: { viewState.pendingUse != nil },
                    set: { if !$0 { viewState.pendingUse = nil } }
                ),
                presenting: viewState.pendingUse
            ) { _ in
                Button("使う") { viewState.confirmUse() }
                Button("やめる", role: .cancel) {}
            } message: { item in
                Text("\(item.title): \(item.detail)。今日が終わると効果はなくなります。")
            }
        }
    }
}

#Preview {
    ShopView(walletStore: .inMemory)
}
