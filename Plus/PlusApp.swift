//
//  PlusApp.swift
//  Plus
//
//  Created by mi7 on 2026/12/03.
//

import SwiftUI

@main
struct PlusApp: App {
    @State private var recordStore = PracticeRecordStore.make(isStoredInMemoryOnly: false)
    @State private var photoStore = HomePhotoStore(service: HomePhotoService())
    @State private var walletStore = WalletStore.make(isStoredInMemoryOnly: false)
    @State private var reminderStore = ReminderStore(
        settingsService: ReminderSettingsService(),
        notificationService: ReminderNotificationService()
    )

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(\.practiceRecordStore, recordStore)
                .environment(\.homePhotoStore, photoStore)
                .environment(\.walletStore, walletStore)
                .environment(\.reminderStore, reminderStore)
        }
    }
}
