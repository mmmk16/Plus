import Observation
import PhotosUI
import SwiftUI

/// 設定画面の状態。写真ピッカーで選ばれた写真を読み込み、ホームの写真に設定する。リマインダーの時刻を、時刻の選択部品の値と変換する。
@MainActor @Observable
final class SettingsViewState {
    /// 写真ピッカーで選ばれた項目。読み込みが終わると `nil` に戻す。
    var selectedItem: PhotosPickerItem?
    /// 選ばれた写真を読み込んでいる最中か。
    private(set) var isLoading = false
    /// 選ばれた写真を読み込めなかったときの、利用者向けの説明。
    private(set) var errorMessage: String?

    /// 選ばれた写真を読み込み、ホームの写真として `store` に設定する。
    func applySelectedPhoto(to store: HomePhotoStore) async {
        guard let item = selectedItem else { return }
        isLoading = true
        defer {
            isLoading = false
            selectedItem = nil
        }
        guard let data = try? await item.loadTransferable(type: Data.self) else {
            errorMessage = "写真を読み込めませんでした"
            return
        }
        errorMessage = nil
        await store.setImage(from: data)
    }

    /// リマインダーの時刻を、時刻の選択部品に渡す日時にする。日付の部分は今日。
    func reminderTime(for settings: ReminderSettings) -> Date {
        Calendar.current.date(bySettingHour: settings.hour, minute: settings.minute, second: 0, of: Date()) ?? Date()
    }

    /// 時刻の選択部品で選ばれた日時から時と分を取り出し、リマインダーの時刻として `store` に設定する。
    func setReminderTime(_ date: Date, on store: ReminderStore) async {
        let components = Calendar.current.dateComponents([.hour, .minute], from: date)
        await store.setTime(hour: components.hour ?? 0, minute: components.minute ?? 0)
    }
}
