import PhotosUI
import SwiftUI

/// 設定画面。ホームの写真パネルに出す写真を選び、学習のリマインダー(通知)を切り替える。
struct SettingsView: View {
    @Environment(\.homePhotoStore) private var photoStore
    @Environment(\.reminderStore) private var reminderStore
    @Environment(\.openURL) private var openURL
    @State private var viewState = SettingsViewState()

    var body: some View {
        @Bindable var viewState = viewState
        NavigationStack {
            Form {
                Section("ホームの写真") {
                    if let image = photoStore.image {
                        currentPhoto(image)
                    }
                    PhotosPicker(selection: $viewState.selectedItem, matching: .images) {
                        Label("写真を選ぶ", systemImage: "photo")
                    }
                    if photoStore.image != nil {
                        Button("写真を外す", systemImage: "trash", role: .destructive) {
                            photoStore.remove()
                        }
                    }
                    if viewState.isLoading {
                        ProgressView("写真を読み込んでいます")
                    }
                    if let errorMessage = viewState.errorMessage ?? photoStore.errorMessage {
                        Label(errorMessage, systemImage: "exclamationmark.triangle")
                            .foregroundStyle(.red)
                    }
                }
                reminderSection
            }
            .navigationTitle("設定")
            .task(id: viewState.selectedItem) {
                await viewState.applySelectedPhoto(to: photoStore)
            }
        }
    }

    /// リマインダーのオン・オフと時刻。通知が許可されていないときは、本体の設定への案内を出す。
    private var reminderSection: some View {
        Section {
            Toggle("リマインダー", isOn: Binding(
                get: { reminderStore.settings.isEnabled },
                set: { isEnabled in Task { await reminderStore.setEnabled(isEnabled) } }
            ))
            if reminderStore.settings.isEnabled {
                DatePicker(
                    "時刻",
                    selection: Binding(
                        get: { viewState.reminderTime(for: reminderStore.settings) },
                        set: { date in Task { await viewState.setReminderTime(date, on: reminderStore) } }
                    ),
                    displayedComponents: .hourAndMinute
                )
            }
            if reminderStore.authorization == .denied {
                Label("本体の設定で、このアプリの通知がオフになっています", systemImage: "bell.slash")
                    .foregroundStyle(.secondary)
                Button("本体の設定を開く") {
                    if let url = URL(string: UIApplication.openNotificationSettingsURLString) { openURL(url) }
                }
            }
            if let errorMessage = reminderStore.errorMessage {
                Label(errorMessage, systemImage: "exclamationmark.triangle")
                    .foregroundStyle(.red)
            }
        } header: {
            Text("リマインダー")
        } footer: {
            Text("決めた時刻に、通知で学習を知らせます。その日の目標を達成した日は知らせません。")
        }
    }

    /// いま設定している写真の小さな表示。
    private func currentPhoto(_ image: UIImage) -> some View {
        Color.clear
            .frame(height: 160)
            .overlay {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            }
            .clipShape(.rect(cornerRadius: 12))
            .accessibilityElement()
            .accessibilityLabel("いまのホームの写真")
    }
}

#Preview {
    SettingsView()
}
