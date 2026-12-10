import Foundation

final class PhraseStore {
    static let shared = PhraseStore()

    private let lock = NSLock()
    private let fileURL: URL
    private var cached: [Phrase]?

    private init() {
        let fileManager = FileManager.default
        let directory = (try? fileManager.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )) ?? fileManager.temporaryDirectory

        self.fileURL = directory.appendingPathComponent("motivador-phrases.json")
    }

    func all() -> [Phrase] {
        lock.lock()
        defer { lock.unlock() }
        return loadLocked().sorted { $0.receivedAt > $1.receivedAt }
    }

    func today() -> [Phrase] {
        let key = BrasiliaTime.todayKey()
        return all().filter { $0.localDate == key }
    }

    func hasTodayPhrase(periodo: String) -> Bool {
        let key = BrasiliaTime.todayKey()
        return all().contains { $0.localDate == key && $0.periodo == periodo }
    }

    @discardableResult
    func insertIfNeeded(_ phrase: Phrase) -> Bool {
        lock.lock()
        defer { lock.unlock() }

        var items = loadLocked()
        let alreadyExists = items.contains {
            $0.remoteId == phrase.remoteId &&
            $0.periodo == phrase.periodo &&
            $0.localDate == phrase.localDate
        }
        guard !alreadyExists else { return false }

        items.append(phrase)
        saveLocked(items)
        return true
    }

    func markNotified(remoteId: String, periodo: String, localDate: String, at date: Date = Date()) {
        lock.lock()
        defer { lock.unlock() }

        var items = loadLocked()
        guard let index = items.firstIndex(where: {
            $0.remoteId == remoteId &&
            $0.periodo == periodo &&
            $0.localDate == localDate
        }) else {
            return
        }

        items[index].notifiedAt = date
        saveLocked(items)
    }

    func purge(before dateKey: String) {
        lock.lock()
        defer { lock.unlock() }

        let items = loadLocked()
        let filtered = items.filter { $0.localDate >= dateKey }
        if filtered.count != items.count {
            saveLocked(filtered)
        }
    }

    private func loadLocked() -> [Phrase] {
        if let cached {
            return cached
        }

        guard let data = try? Data(contentsOf: fileURL) else {
            cached = []
            return []
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let items = (try? decoder.decode([Phrase].self, from: data)) ?? []
        cached = items
        return items
    }

    private func saveLocked(_ items: [Phrase]) {
        cached = items

        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        guard let data = try? encoder.encode(items) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }
}
