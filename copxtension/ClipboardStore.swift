import AppKit
import CryptoKit
import Foundation

enum ClipboardItemType: String, Codable {
    case text
    case image
}

struct ClipboardEntry: Identifiable, Codable, Equatable {
    let id: UUID
    let type: ClipboardItemType
    let text: String?
    let imageFilename: String?
    let imageHash: String?
    let copiedAt: Date

    init(id: UUID = UUID(), text: String, copiedAt: Date = Date()) {
        self.id = id
        type = .text
        self.text = text
        imageFilename = nil
        imageHash = nil
        self.copiedAt = copiedAt
    }

    init(
        id: UUID = UUID(),
        imageFilename: String,
        imageHash: String,
        copiedAt: Date = Date()
    ) {
        self.id = id
        type = .image
        text = nil
        self.imageFilename = imageFilename
        self.imageHash = imageHash
        self.copiedAt = copiedAt
    }
}

final class ClipboardStore: ObservableObject {
    static let maxHistoryCount = 50

    @Published private(set) var items: [ClipboardEntry] = []

    private let defaults: UserDefaults
    private let storageKey = "clipboardHistory.v2"

    private var imageDirectory: URL {
        let baseURL = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return baseURL
            .appendingPathComponent("copxtension", isDirectory: true)
            .appendingPathComponent("Images", isDirectory: true)
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        load()
    }

    func addText(_ text: String) {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return
        }

        if let existingIndex = items.firstIndex(where: { $0.type == .text && $0.text == text }) {
            let existing = items.remove(at: existingIndex)
            items.insert(ClipboardEntry(id: existing.id, text: text), at: 0)
        } else {
            items.insert(ClipboardEntry(text: text), at: 0)
        }

        trimHistory()
        save()
    }

    func addImage(_ imageData: Data) {
        guard let pngData = Self.pngData(from: imageData) else {
            return
        }

        let hash = Self.hash(for: pngData)

        if let existingIndex = items.firstIndex(where: { $0.type == .image && $0.imageHash == hash }) {
            let existing = items.remove(at: existingIndex)
            items.insert(existing, at: 0)
            save()
            return
        }

        do {
            try ensureImageDirectoryExists()
            let filename = "\(hash).png"
            let fileURL = imageDirectory.appendingPathComponent(filename)

            if !FileManager.default.fileExists(atPath: fileURL.path) {
                try pngData.write(to: fileURL, options: .atomic)
            }

            items.insert(ClipboardEntry(imageFilename: filename, imageHash: hash), at: 0)
            trimHistory()
            save()
        } catch {
            return
        }
    }

    func copy(_ item: ClipboardEntry) {
        switch item.type {
        case .text:
            guard let text = item.text else {
                return
            }

            let pasteboard = NSPasteboard.general
            pasteboard.clearContents()
            pasteboard.setString(text, forType: .string)
            addText(text)

        case .image:
            guard let imageData = imageData(for: item) else {
                return
            }

            let pasteboard = NSPasteboard.general
            pasteboard.clearContents()
            pasteboard.setData(imageData, forType: .png)

            if let image = NSImage(data: imageData), let tiffData = image.tiffRepresentation {
                pasteboard.setData(tiffData, forType: .tiff)
            }

            if let imageHash = item.imageHash,
               let existingIndex = items.firstIndex(where: { $0.type == .image && $0.imageHash == imageHash }) {
                let existing = items.remove(at: existingIndex)
                items.insert(existing, at: 0)
                save()
            }
        }
    }

    func delete(_ item: ClipboardEntry) {
        items.removeAll { $0.id == item.id }

        if item.type == .image, let imageFilename = item.imageFilename {
            try? FileManager.default.removeItem(at: imageDirectory.appendingPathComponent(imageFilename))
        }

        save()
    }

    func clear() {
        items.removeAll()
        try? FileManager.default.removeItem(at: imageDirectory)
        save()
    }

    func image(for item: ClipboardEntry) -> NSImage? {
        guard let data = imageData(for: item) else {
            return nil
        }

        return NSImage(data: data)
    }

    private func imageData(for item: ClipboardEntry) -> Data? {
        guard item.type == .image, let imageFilename = item.imageFilename else {
            return nil
        }

        return try? Data(contentsOf: imageDirectory.appendingPathComponent(imageFilename))
    }

    private func trimHistory() {
        guard items.count > Self.maxHistoryCount else {
            return
        }

        let removedItems = items.dropFirst(Self.maxHistoryCount)
        items = Array(items.prefix(Self.maxHistoryCount))

        for item in removedItems where item.type == .image {
            if let imageFilename = item.imageFilename {
                try? FileManager.default.removeItem(at: imageDirectory.appendingPathComponent(imageFilename))
            }
        }
    }

    private func ensureImageDirectoryExists() throws {
        try FileManager.default.createDirectory(
            at: imageDirectory,
            withIntermediateDirectories: true
        )
    }

    private func load() {
        guard let data = defaults.data(forKey: storageKey) else {
            migrateLegacyTextHistoryIfNeeded()
            return
        }

        do {
            items = try JSONDecoder().decode([ClipboardEntry].self, from: data)
        } catch {
            items = []
        }
    }

    private func migrateLegacyTextHistoryIfNeeded() {
        guard let data = defaults.data(forKey: "clipboardHistory"),
              let legacyItems = try? JSONDecoder().decode([LegacyClipboardEntry].self, from: data) else {
            return
        }

        items = legacyItems.map { ClipboardEntry(id: $0.id, text: $0.text, copiedAt: $0.copiedAt) }
        save()
    }

    private func save() {
        do {
            let data = try JSONEncoder().encode(items)
            defaults.set(data, forKey: storageKey)
        } catch {
            defaults.removeObject(forKey: storageKey)
        }
    }

    private static func pngData(from data: Data) -> Data? {
        if let image = NSImage(data: data) {
            return pngData(from: image)
        }

        return nil
    }

    private static func pngData(from image: NSImage) -> Data? {
        guard let tiffData = image.tiffRepresentation,
              let bitmap = NSBitmapImageRep(data: tiffData) else {
            return nil
        }

        return bitmap.representation(using: .png, properties: [:])
    }

    private static func hash(for data: Data) -> String {
        SHA256.hash(data: data)
            .map { String(format: "%02x", $0) }
            .joined()
    }
}

private struct LegacyClipboardEntry: Codable {
    let id: UUID
    let text: String
    let copiedAt: Date
}
