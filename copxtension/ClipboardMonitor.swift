import AppKit
import Foundation

final class ClipboardMonitor {
    private weak var store: ClipboardStore?
    private var timer: Timer?
    private var lastChangeCount: Int
    private let pasteboard: NSPasteboard
    private let interval: TimeInterval

    init(
        store: ClipboardStore,
        pasteboard: NSPasteboard = .general,
        interval: TimeInterval = 0.8
    ) {
        self.store = store
        self.pasteboard = pasteboard
        self.interval = interval
        lastChangeCount = pasteboard.changeCount
    }

    func start() {
        stop()

        let timer = Timer(timeInterval: interval, repeats: true) { [weak self] _ in
            self?.checkPasteboard()
        }

        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    private func checkPasteboard() {
        guard pasteboard.changeCount != lastChangeCount else {
            return
        }

        lastChangeCount = pasteboard.changeCount

        if let imageData = imageDataFromPasteboard() {
            store?.addImage(imageData)
            return
        }

        if let text = pasteboard.string(forType: .string) {
            store?.addText(text)
        }
    }

    private func imageDataFromPasteboard() -> Data? {
        let imageTypes: [NSPasteboard.PasteboardType] = [
            .png,
            NSPasteboard.PasteboardType("public.jpeg"),
            .tiff
        ]

        for type in imageTypes {
            if let data = pasteboard.data(forType: type) {
                return data
            }
        }

        let images = pasteboard.readObjects(forClasses: [NSImage.self]) as? [NSImage]

        guard let image = images?.first,
              let tiffData = image.tiffRepresentation else {
            return nil
        }

        return tiffData
    }
}
