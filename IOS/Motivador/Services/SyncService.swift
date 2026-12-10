import Foundation

enum BrasiliaTime {
    static let timeZone = TimeZone(identifier: "America/Sao_Paulo")
        ?? TimeZone(secondsFromGMT: -3 * 60 * 60)!

    static var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        return calendar
    }

    static func hour(_ date: Date = Date()) -> Int {
        calendar.component(.hour, from: date)
    }

    static func todayKey(_ date: Date = Date()) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = timeZone
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }

    static func nextExpectedWindowLabel() -> String {
        switch hour() {
        case 0..<5:
            return "Próxima frase prevista às 05:00 (horário de Brasília)."
        case 5..<18:
            return "Próxima frase prevista às 18:00 (horário de Brasília)."
        default:
            return "Novas frases a partir das 05:00 (horário de Brasília) de amanhã."
        }
    }

    static func nextEventDate(after date: Date = Date()) -> Date {
        let cal = calendar
        let startOfDay = cal.startOfDay(for: date)
        var best: Date?

        for dayOffset in 0...2 {
            guard let day = cal.date(byAdding: .day, value: dayOffset, to: startOfDay) else {
                continue
            }

            for (hour, minute) in [(5, 0), (18, 0)] {
                guard let candidate = cal.date(
                    bySettingHour: hour,
                    minute: minute,
                    second: 0,
                    of: day
                ) else {
                    continue
                }

                guard candidate > date.addingTimeInterval(1) else { continue }
                if best == nil || candidate < best! {
                    best = candidate
                }
            }
        }

        return best ?? date.addingTimeInterval(60 * 60)
    }

    static func periodLabel(_ periodo: String) -> String {
        switch periodo {
        case "manha":
            return "Motivação da manhã (05:00)"
        case "tarde":
            return "Motivação da tarde (18:00)"
        default:
            return "Motivador Diário"
        }
    }
}

struct SyncReport {
    var inserted = 0
    var attempted = 0
    var hadNetworkFailure = false
    var hadServerFailure = false
    var hadAuthFailure = false
    var pendingRelease = false
    var cancelled = false
}

struct SyncService {
    private let api = APIClient()
    private let store = PhraseStore.shared

    func currentAvailablePeriods(now: Date = Date()) -> [String] {
        let hour = BrasiliaTime.hour(now)
        if hour >= 18 {
            return ["manha", "tarde"]
        }
        if hour >= 5 {
            return ["manha"]
        }
        return []
    }

    func sync(force: Bool) async -> SyncReport {
        var report = SyncReport()

        for periodo in currentAvailablePeriods() {
            if Task.isCancelled {
                report.cancelled = true
                return report
            }

            if !force && store.hasTodayPhrase(periodo: periodo) {
                continue
            }

            report.attempted += 1

            do {
                let dto = try await api.fetchPhrase(periodo: periodo)

                if Task.isCancelled {
                    report.cancelled = true
                    return report
                }

                let phrase = Phrase(
                    dto: dto,
                    periodo: periodo,
                    localDate: BrasiliaTime.todayKey()
                )

                if store.insertIfNeeded(phrase) {
                    report.inserted += 1
                }
            } catch let error as APIError {
                switch error {
                case .http(404):
                    report.pendingRelease = true
                case .http(401), .http(403):
                    report.hadAuthFailure = true
                case .http(let code) where code >= 500:
                    report.hadServerFailure = true
                case .transport:
                    report.hadNetworkFailure = true
                case .http(_), .invalidResponse, .decodingFailed:
                    report.hadServerFailure = true
                }
            } catch is CancellationError {
                report.cancelled = true
                return report
            } catch {
                report.hadNetworkFailure = true
            }
        }

        return report
    }

    func phraseForCurrentPeriod(now: Date = Date()) -> Phrase? {
        let hour = BrasiliaTime.hour(now)
        let periodo: String?
        if hour >= 18 {
            periodo = "tarde"
        } else if hour >= 5 {
            periodo = "manha"
        } else {
            periodo = nil
        }

        guard let periodo else { return nil }
        return PhraseStore.shared.today().first { $0.periodo == periodo }
    }
}
