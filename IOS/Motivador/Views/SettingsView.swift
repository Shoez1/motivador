import SwiftUI
import UIKit
import UserNotifications

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage("show_refresh_button") private var showRefreshButton = false
    @State private var notificationStatus: UNAuthorizationStatus = .notDetermined
    @State private var notificationTestMessage: String?
    @State private var copiedDeviceID = false

    var body: some View {
        Form {
            Section {
                Toggle(L10n.settingsShowRefresh, isOn: $showRefreshButton)
                    .tint(Theme.accent)
                    .foregroundColor(Theme.textPrimary)

                Text(L10n.settingsShowRefreshDescription)
                    .font(.footnote)
                    .foregroundColor(Theme.textSecondary)
            } header: {
                Text(L10n.settingsPreferences)
            }
            .listRowBackground(Theme.card)

            Section {
                HStack {
                    Text(L10n.settingsNotifications)
                        .foregroundColor(Theme.textPrimary)
                    Spacer()
                    Text(notificationStatusLabel)
                        .foregroundColor(notificationStatus == .denied ? Theme.evening : Theme.textSecondary)
                }

                Text(L10n.notificationsSchedule)
                    .font(.footnote)
                    .foregroundColor(Theme.textSecondary)

                Text(L10n.notificationsDescription)
                    .font(.footnote)
                    .foregroundColor(Theme.textSecondary)

                if isAuthorized {
                    Button(L10n.notificationsTest) {
                        Task {
                            let scheduled = await NotificationScheduler.scheduleTestNotification()
                            await NotificationScheduler.scheduleDailyNotifications()
                            notificationTestMessage = scheduled
                                ? L10n.notificationsTestScheduled
                                : L10n.notificationsTestFailed
                            notificationStatus = await NotificationScheduler.authorizationStatus()
                        }
                    }
                    .foregroundColor(Theme.accent)
                }

                if notificationStatus == .denied {
                    Button(L10n.openIOSSettings) {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            openURL(url)
                        }
                    }
                    .foregroundColor(Theme.accent)
                }

                if let notificationTestMessage {
                    Text(notificationTestMessage)
                        .font(.footnote)
                        .foregroundColor(Theme.textSecondary)
                }
            } header: {
                Text(L10n.settingsNotifications)
            }
            .listRowBackground(Theme.card)

            Section {
                Text(L10n.deviceID)
                    .foregroundColor(Theme.textPrimary)

                Text(DeviceIdentity.id)
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundColor(Theme.textSecondary)
                    .textSelection(.enabled)

                Text(L10n.deviceIDDescription)
                    .font(.footnote)
                    .foregroundColor(Theme.textSecondary)

                Button(copiedDeviceID ? L10n.copied : L10n.copyDeviceID) {
                    UIPasteboard.general.string = DeviceIdentity.id
                    copiedDeviceID = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        copiedDeviceID = false
                    }
                }
                .foregroundColor(Theme.accent)

                Button(L10n.privacyPolicy) {
                    openURL(AppLinks.privacy)
                }
                .foregroundColor(Theme.accent)

                Button(L10n.support) {
                    openURL(AppLinks.support)
                }
                .foregroundColor(Theme.accent)
            } header: {
                Text(L10n.settingsPrivacy)
            }
            .listRowBackground(Theme.card)

            Section {
                Text(L10n.sourceDescription)
                    .font(.footnote)
                    .foregroundColor(Theme.textSecondary)

                Link("Pensador", destination: AppLinks.pensador)
                    .foregroundColor(Theme.accent)
            } header: {
                Text(L10n.source)
            }
            .listRowBackground(Theme.card)

            Section {
                HStack {
                    Text(L10n.version)
                        .foregroundColor(Theme.textPrimary)
                    Spacer()
                    Text(appVersion)
                        .foregroundColor(Theme.textSecondary)
                }

                Text(L10n.settingsAboutText)
                    .font(.body)
                    .foregroundColor(Theme.textPrimary)
                    .lineSpacing(3)

                Text(L10n.signature)
                    .font(.footnote.bold())
                    .foregroundColor(Theme.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 8)
            } header: {
                Text(L10n.settingsAbout)
            }
            .listRowBackground(Theme.card)
        }
        .scrollContentBackground(.hidden)
        .background(Theme.background.ignoresSafeArea())
        .navigationTitle(L10n.settings)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button(L10n.done) {
                    dismiss()
                }
                .foregroundColor(Theme.accent)
            }
        }
        .task {
            await refreshNotificationState()
        }
        .onChange(of: scenePhase) { phase in
            guard phase == .active else { return }
            Task { await refreshNotificationState() }
        }
    }

    private var isAuthorized: Bool {
        switch notificationStatus {
        case .authorized, .provisional, .ephemeral:
            return true
        default:
            return false
        }
    }

    private var appVersion: String {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "1.1"
        let build = info?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }

    private func refreshNotificationState() async {
        notificationStatus = await NotificationScheduler.authorizationStatus()
        if isAuthorized {
            await NotificationScheduler.scheduleDailyNotifications()
        }
    }

    private var notificationStatusLabel: String {
        switch notificationStatus {
        case .authorized, .provisional, .ephemeral:
            return L10n.notificationsAllowed
        case .denied:
            return L10n.notificationsDenied
        case .notDetermined:
            return L10n.notificationsUndetermined
        @unknown default:
            return L10n.notificationsUndetermined
        }
    }
}
