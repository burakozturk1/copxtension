import AppKit
import Foundation

struct ClipboardEntry: Identifiable, Codable, Equatable {
    let id: UUID
    let text: String
    let copiedAt: Date

    init(id: UUID = UUID(), text: String, copiedAt: Date = Date()) {
        self.id = id
        self.text = text
        self.copiedAt = copiedAt
    }
}

final class ClipboardStore: ObservableObject {
    static let maxHistoryCount = 50

    @Published private(set) var items: [ClipboardEntry] = []

    private let defaults: UserDefaults
    private let storageKey = "clipboardHistory"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        load()
    }

    func add(_ text: String) {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return
        }

        if let existingIndex = items.firstIndex(where: { $0.text == text }) {
            let existing = items.remove(at: existingIndex)
            items.insert(ClipboardEntry(id: existing.id, text: existing.text), at: 0)
        } else {
            items.insert(ClipboardEntry(text: text), at: 0)
        }

        if items.count > Self.maxHistoryCount {
            items = Array(items.prefix(Self.maxHistoryCount))
        }

        save()
    }

    func copy(_ item: ClipboardEntry) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(item.text, forType: .string)
        add(item.text)
    }

    func delete(_ item: ClipboardEntry) {
        items.removeAll { $0.id == item.id }
        save()
    }

    func clear() {
        items.removeAll()
        save()
    }

    private func load() {
        guard let data = defaults.data(forKey: storageKey) else {
            return
        }

        do {
            items = try JSONDecoder().decode([ClipboardEntry].self, from: data)
        } catch {
            items = []
        }
    }

    private func save() {
        do {
            let data = try JSONEncoder().encode(items)
            defaults.set(data, forKey: storageKey)
        } catch {
            defaults.removeObject(forKey: storageKey)
        }
    }
}
