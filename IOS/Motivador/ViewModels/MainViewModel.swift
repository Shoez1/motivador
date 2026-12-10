import Combine
import Foundation

@MainActor
final class MainViewModel: ObservableObject {
    @Published private(set) var todayPhrases: [Phrase] = []
    @Published private(set) var fallbackPhrase: Phrase?
    @Published private(set) var isLoading = true
    @Published private(set) var isSyncing = false
    @Published private(set) var statusMessage = ""
    @Published private(set) var isError = false

    private let service = SyncService()
    private var hasStarted = false

    var latestPhrase: Phrase? {
        todayPhrases.max { $0.receivedAt < $1.receivedAt } ?? fallbackPhrase
    }

    var previousPhrases: [Phrase] {
        guard let latestPhrase else { return [] }
        return todayPhrases
            .filter { $0.id != latestPhrase.id }
            .sorted { $0.receivedAt > $1.receivedAt }
    }

    func start() async {
        guard !hasStarted else { return }
        hasStarted = true

        PhraseStore.shared.purge(before: BrasiliaTime.todayKey())
        reloadFromCache()
        isLoading = false

        if todayPhrases.isEmpty {
            statusMessage = BrasiliaTime.nextExpectedWindowLabel()
            isError = false
        }

        _ = await NotificationScheduler.requestAuthorizationIfNeeded()
        await NotificationScheduler.scheduleDailyNotifications()
        await sync(force: false, initiatedByUser: false)
        BackgroundRefresh.schedule()
    }

    func appBecameActive() async {
        guard hasStarted else { return }
        reloadFromCache()
        await NotificationScheduler.scheduleDailyNotifications()
        await sync(force: false, initiatedByUser: false)
        BackgroundRefresh.schedule()
    }

    func sync(force: Bool, initiatedByUser: Bool) async {
        guard !isSyncing else { return }
        isSyncing = true
        defer { isSyncing = false }

        _ = initiatedByUser

        let report = await service.sync(force: force)
        reloadFromCache()

        if report.cancelled {
            return
        }

        statusMessage = statusMessage(for: report)
        isError = todayPhrases.isEmpty &&
            (report.hadNetworkFailure || report.hadServerFailure || report.hadAuthFailure)
    }

    private func reloadFromCache() {
        todayPhrases = PhraseStore.shared.today()
            .sorted { $0.receivedAt > $1.receivedAt }
        updateFallbackPhrase()
    }

    private func updateFallbackPhrase() {
        guard todayPhrases.isEmpty else {
            fallbackPhrase = nil
            return
        }

        let hour = BrasiliaTime.hour()
        let periodo: String?
        if hour >= 18 {
            periodo = "tarde"
        } else if hour >= 5 {
            periodo = "manha"
        } else {
            periodo = nil
        }

        fallbackPhrase = periodo.map { FallbackPhrases.phrase(for: $0) }
    }

    private func statusMessage(for report: SyncReport) -> String {
        if report.inserted > 0 {
            return L10n.statusSynced
        }
        if !todayPhrases.isEmpty && report.hadNetworkFailure {
            return L10n.statusOfflineCached
        }
        if !todayPhrases.isEmpty && report.hadAuthFailure {
            return L10n.statusAuthFailedCached
        }
        if !todayPhrases.isEmpty && report.hadServerFailure {
            return L10n.statusServerErrorCached
        }
        if !todayPhrases.isEmpty && report.pendingRelease {
            return L10n.statusPendingReleaseCached
        }
        if !todayPhrases.isEmpty && report.attempted == 0 {
            return L10n.statusAlreadyUpdated
        }
        if !todayPhrases.isEmpty {
            return L10n.statusSyncDone
        }

        if report.hadAuthFailure {
            return L10n.statusAuthFailed
        }
        if report.hadServerFailure {
            return L10n.statusServerError
        }
        if report.hadNetworkFailure {
            return L10n.statusOffline
        }
        if report.pendingRelease {
            return L10n.statusPendingRelease
        }
        return BrasiliaTime.nextExpectedWindowLabel()
    }
}
