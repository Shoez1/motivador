import BackgroundTasks
import Foundation

enum BackgroundRefresh {
    static let taskIdentifier = "com.mtsproduction.motivador.refresh"

    static func register() {
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: taskIdentifier,
            using: nil
        ) { task in
            guard let refreshTask = task as? BGAppRefreshTask else {
                task.setTaskCompleted(success: false)
                return
            }
            handle(refreshTask)
        }
    }

    static func schedule(after date: Date? = nil) {
        let request = BGAppRefreshTaskRequest(identifier: taskIdentifier)
        request.earliestBeginDate = date ?? BrasiliaTime.nextEventDate()

        BGTaskScheduler.shared.cancel(taskRequestWithIdentifier: taskIdentifier)
        try? BGTaskScheduler.shared.submit(request)
    }

    private static func handle(_ task: BGAppRefreshTask) {
        // Deixa a próxima janela já enfileirada antes de executar o trabalho.
        schedule()

        let service = SyncService()
        let work = Task { () -> Bool in
            let report = await service.sync(force: false)

            if Task.isCancelled {
                return false
            }

            if (report.pendingRelease || report.hadNetworkFailure || report.hadServerFailure),
               shouldRetrySoon() {
                schedule(after: Date().addingTimeInterval(20 * 60))
            }

            return !Task.isCancelled
        }

        task.expirationHandler = {
            work.cancel()
        }

        Task {
            let success = await work.value
            task.setTaskCompleted(success: success)
        }
    }

    private static func shouldRetrySoon(now: Date = Date()) -> Bool {
        let hour = BrasiliaTime.hour(now)
        let minute = BrasiliaTime.calendar.component(.minute, from: now)
        return (hour == 5 && minute < 45) || (hour == 18 && minute < 45)
    }
}
