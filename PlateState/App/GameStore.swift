import Foundation
import SwiftUI

/// Bridges the Foundation-only `TripLibrary` to SwiftUI, and owns the save.
///
/// The library is a value type, so every mutation is "copy, mutate, publish,
/// write". The file is a few kilobytes, so saving on each change is cheap and
/// means nothing is ever lost if the app is killed.
@MainActor
final class GameStore: ObservableObject {

    struct EvictionNotice: Identifiable, Equatable {
        let id = UUID()
        let droppedTripName: String
    }

    @Published private(set) var library: TripLibrary
    @Published var evictionNotice: EvictionNotice?
    @Published private(set) var lastSaveError: String?

    let storage: TripStorage

    init(storage: TripStorage? = nil) {
        let resolved: TripStorage
        if let storage {
            resolved = storage
        } else if let url = try? TripStorage.defaultFileURL() {
            resolved = TripStorage(fileURL: url)
        } else {
            // Practically unreachable inside an app container; still, never
            // crash on launch over a missing Application Support directory.
            let fallback = URL(fileURLWithPath: NSTemporaryDirectory())
                .appendingPathComponent("platstate-library.json")
            resolved = TripStorage(fileURL: fallback)
        }
        self.storage = resolved
        self.library = resolved.load()
    }

    // MARK: - Reads

    var trips: [Trip] { library.trips }
    var allTimeCount: Int { library.allTimeCount }
    var allTimePoints: Int { library.allTimePoints }
    var bestTrip: Trip? { library.bestTrip }
    var isFull: Bool { library.isFull }
    var remainingSlots: Int { library.remainingSlots }

    func trip(id: UUID) -> Trip? { library.trip(id: id) }

    func isSpotted(_ code: String, in tripID: UUID) -> Bool {
        library.trip(id: tripID)?.hasSpotted(code) ?? false
    }

    // MARK: - Mutations

    /// Creates a trip and reports if the ten-trip cap dropped an older one.
    @discardableResult
    func addTrip(named name: String, startedOn: Date = Date()) -> Trip? {
        let result = library.addTrip(name: name, startedOn: startedOn)
        if let evicted = result.evicted, evicted.id != result.trip.id {
            evictionNotice = EvictionNotice(droppedTripName: evicted.name)
        }
        persist()
        return library.trip(id: result.trip.id) != nil ? result.trip : nil
    }

    /// Returns the new spotted state, or nil if the code is unknown.
    @discardableResult
    func toggle(code: String, in tripID: UUID) -> Bool? {
        let state = library.toggle(code: code, in: tripID)
        if state != nil { persist() }
        return state
    }

    func setPlate(code: String, seen: Bool, in tripID: UUID) {
        library.setPlate(code: code, seen: seen, in: tripID)
        persist()
    }

    func clearPlates(in tripID: UUID) {
        for plate in PlateCatalog.plates {
            library.setPlate(code: plate.code, seen: false, in: tripID)
        }
        persist()
    }

    func rename(tripID: UUID, to name: String) {
        library.renameTrip(id: tripID, to: name)
        persist()
    }

    func delete(tripID: UUID) {
        library.deleteTrip(id: tripID)
        persist()
    }

    // MARK: - Persistence

    private func persist() {
        do {
            try storage.save(library)
            lastSaveError = nil
        } catch {
            lastSaveError = error.localizedDescription
        }
    }

    /// Retry after a failed write (shown as a small banner if it happens).
    func retrySave() {
        persist()
    }
}
