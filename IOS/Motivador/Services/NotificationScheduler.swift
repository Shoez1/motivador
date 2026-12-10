import Foundation
import UserNotifications

enum NotificationScheduler {
    private static let dailyPrefix = "motivador-daily-"
    private static let testIdentifier = "motivador-test"

    struct DailySlot {
        let periodo: String
        let hour: Int
        let title: String
        let body: String
    }

    static let dailySlots: [DailySlot] = [
        DailySlot(
            periodo: "manha",
            hour: 5,
            title: "Motivação da manhã (05:00)",
            body: "Sua nova frase da manhã já está disponível. Toque para ler."
        ),
        DailySlot(
            periodo: "tarde",
            hour: 18,
            title: "Motivação da tarde (18:00)",
            body: "Sua nova frase da tarde já está disponível. Toque para ler."
        )
    ]

    static func requestAuthorizationIfNeeded() async -> Bool {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()

        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            return true
        case .denied:
            return false
        case .notDetermined:
            do {
                return try await center.requestAuthorization(options: [.alert, .sound, .badge])
            } catch {
                return false
            }
        @unknown default:
            return false
        }
    }

    /// Agenda (ou reagenda) as duas notificações diárias, sempre no horário de Brasília.
    @discardableResult
    static func scheduleDailyNotifications() async -> Bool {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()

        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            break
        default:
            return false
        }

        center.removePendingNotificationRequests(
            withIdentifiers: dailySlots.map { dailyPrefix + $0.periodo }
        )

        for slot in dailySlots {
            var components = DateComponents()
            components.hour = slot.hour
            components.minute = 0
            components.second = 0
            components.timeZone = BrasiliaTime.timeZone

            let content = UNMutableNotificationContent()
            content.title = slot.title
            content.body = slot.body
            content.sound = .default
            content.threadIdentifier = "motivador_phrases"
            content.userInfo = ["periodo": slot.periodo]

            let trigger = UNCalendarNotificationTrigger(
                dateMatching: components,
                repeats: true
            )

            let request = UNNotificationRequest(
                identifier: dailyPrefix + slot.periodo,
                content: content,
                trigger: trigger
            )

            do {
                try await center.add(request)
            } catch {
                return false
            }
        }

        return true
    }

    /// Agenda uma notificação de teste para daqui a alguns segundos.
    @discardableResult
    static func scheduleTestNotification(after seconds: TimeInterval = 5) async -> Bool {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()

        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            break
        default:
            return false
        }

        center.removePendingNotificationRequests(withIdentifiers: [testIdentifier])

        let content = UNMutableNotificationContent()
        content.title = "Teste de notificação"
        content.body = "Se você está vendo isto, as notificações do Motivador Diário estão funcionando."
        content.sound = .default
        content.threadIdentifier = "motivador_phrases"

        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: max(1, seconds),
            repeats: false
        )

        let request = UNNotificationRequest(
            identifier: testIdentifier,
            content: content,
            trigger: trigger
        )

        do {
            try await center.add(request)
            return true
        } catch {
            return false
        }
    }

    static func authorizationStatus() async -> UNAuthorizationStatus {
        await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
    }

    static func pendingDailyCount() async -> Int {
        let requests = await UNUserNotificationCenter.current().pendingNotificationRequests()
        return requests.filter { $0.identifier.hasPrefix(dailyPrefix) }.count
    }
}
