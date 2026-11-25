import Foundation
import Observation
import UIKit

struct SavedCalc: Codable, Identifiable, Equatable {
    var id = UUID()
    let toolID: String
    let toolTitle: String
    let date: Date
    /// The fields as typed, so opening a saved entry restores the form.
    let inputs: [String: String]
    let rows: [ResultRow]
}

/// Saved calculations, newest first, in one JSON file in Application Support. Nothing leaves the phone.
@MainActor
@Observable
final class HistoryStore {
    static let limit = 200
    nonisolated static var defaultURL: URL {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return dir.appendingPathComponent("history.json")
    }

    private(set) var items: [SavedCalc] = []
    private let url: URL
    /// One PNG result card per saved entry that has one, named by the entry's id.
    private var cardsDir: URL { url.deletingLastPathComponent().appendingPathComponent("cards", isDirectory: true) }

    func cardURL(for item: SavedCalc) -> URL { cardsDir.appendingPathComponent(item.id.uuidString + ".png") }

    func card(for item: SavedCalc) -> UIImage? { UIImage(contentsOfFile: cardURL(for: item).path) }

    init(url: URL = HistoryStore.defaultURL) {
        self.url = url
        if let data = try? Data(contentsOf: url), let saved = try? JSONDecoder().decode([SavedCalc].self, from: data) {
            items = saved
        }
    }

    func add(_ item: SavedCalc, card: UIImage? = nil) {
        if let data = card?.pngData() {
            try? FileManager.default.createDirectory(at: cardsDir, withIntermediateDirectories: true)
            try? data.write(to: cardURL(for: item), options: .atomic)
        }
        items.insert(item, at: 0)
        while items.count > Self.limit { try? FileManager.default.removeItem(at: cardURL(for: items.removeLast())) }
        persist()
    }

    func remove(at offsets: IndexSet) {
        for i in offsets.sorted(by: >) { try? FileManager.default.removeItem(at: cardURL(for: items.remove(at: i))) }
        persist()
    }

    func clear() {
        items = []
        try? FileManager.default.removeItem(at: cardsDir)
        persist()
    }

    private func persist() {
        try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        if let data = try? JSONEncoder().encode(items) { try? data.write(to: url, options: .atomic) }
    }
}
