import SwiftUI

/// ホーム、ショップ、設定をタブで切り替える最上位の画面。前面に来たときと、今日の目標の達成が変わったときに、リマインダーの予約を作り直す。
struct RootView: View {
    @Environment(\.walletStore) private var walletStore
    @Environment(\.practiceRecordStore) private var recordStore
    @Environment(\.reminderStore) private var reminderStore
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        TabView {
            Tab("ホーム", systemImage: "house") {
                HomeView()
            }
            Tab("ショップ", systemImage: "bag") {
                ShopView(walletStore: walletStore)
            }
            Tab("設定", systemImage: "gearshape") {
                SettingsView()
            }
        }
        .task(id: reminderRefreshKey) {
            guard scenePhase == .active else { return }
            await reminderStore.refresh(isGoalAchievedToday: recordStore.dailyGoalStatus.isAchieved)
        }
    }

    /// リマインダーの予約を作り直すきっかけ。前面かどうかと、今日の目標を達成したかが変わると変わる。
    private var reminderRefreshKey: [Bool] {
        [scenePhase == .active, recordStore.dailyGoalStatus.isAchieved]
    }
}

#Preview {
    RootView()
}
