import Foundation

/// The whole game state: up to ten trips, newest first.
///
/// Pure value type, Foundation-only, no UI. That is on purpose — it is the part
/// that can be compiled and tested on a plain Linux box, and it is where every
/// rule that could lose a user's history lives.
struct TripLibrary: Codable, Equatable {

    /// Hard cap on stored trips. Starting an 11th trip drops the oldest one;
    /// `addTrip` reports which trip it evicted so the UI can say so out loud.
    static let maxTrips = 10

    /// Schema version, so a future build can migrate rather than guess.
    static let currentVersion = 1

    private(set) var version: Int
    private(set) var trips: [Trip]

    init(trips: [Trip] = []) {
        self.version = TripLibrary.currentVersion
        self.trips = TripLibrary.ordered(trips)
    }

    // MARK: - Ordering and the ten-trip cap

    /// Newest first, at most `maxTrips`, with any duplicate ids collapsed.
    static func ordered(_ trips: [Trip]) -> [Trip] {
        var seenIDs = Set<UUID>()
        var unique: [Trip] = []
        for trip in trips.sorted(by: { $0.startedOn > $1.startedOn }) {
            if seenIDs.insert(trip.id).inserted {
                unique.append(trip)
            }
        }
        return Array(unique.prefix(maxTrips))
    }

    var count: Int { trips.count }
    var isFull: Bool { trips.count >= TripLibrary.maxTrips }

    /// How many more trips fit before the oldest one is evicted.
    var remainingSlots: Int { max(0, TripLibrary.maxTrips - trips.count) }

    func trip(id: UUID) -> Trip? {
        trips.first { $0.id == id }
    }

    func index(of id: UUID) -> Int? {
        trips.firstIndex { $0.id == id }
    }

    // MARK: - Mutations

    /// Adds a trip at the front. Returns the new trip plus the trip that fell
    /// off the end, if the cap forced one out.
    @discardableResult
    mutating func addTrip(name: String, startedOn: Date = Date()) -> (trip: Trip, evicted: Trip?) {
        let cleaned = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trip = Trip(name: cleaned.isEmpty ? TripLibrary.fallbackName(for: startedOn) : cleaned,
                        startedOn: startedOn)

        var updated = trips
        updated.insert(trip, at: 0)

        var ordered = TripLibrary.ordered(updated)
        let kept = Set(ordered.map(\.id))
        var evicted: Trip? = updated.first { !kept.contains($0.id) }

        // A backdated trip can be older than everything already stored. The
        // trip the user just created still wins: drop the oldest stored trip
        // instead of quietly discarding the new one.
        if !kept.contains(trip.id), let oldest = ordered.last {
            evicted = oldest
            ordered.removeLast()
            ordered.append(trip)
            ordered.sort { $0.startedOn > $1.startedOn }
        }

        trips = ordered
        return (trip, evicted)
    }

    mutating func deleteTrip(id: UUID) {
        trips.removeAll { $0.id == id }
    }

    mutating func renameTrip(id: UUID, to newName: String) {
        guard let index = index(of: id) else { return }
        let cleaned = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty else { return }
        trips[index].name = cleaned
    }

    /// Spots or un-spots a plate on one trip. Returns the new state
    /// (`true` = now spotted) or nil if the code or trip is unknown.
    @discardableResult
    mutating func toggle(code: String, in id: UUID) -> Bool? {
        guard PlateCatalog.isKnown(code), let index = index(of: id) else { return nil }
        let normalised = code.uppercased()
        if trips[index].plates.contains(normalised) {
            trips[index].plates.remove(normalised)
            return false
        }
        trips[index].plates.insert(normalised)
        return true
    }

    @discardableResult
    mutating func setPlate(code: String, seen: Bool, in id: UUID) -> Bool {
        guard PlateCatalog.isKnown(code), let index = index(of: id) else { return false }
        let normalised = code.uppercased()
        if seen {
            trips[index].plates.insert(normalised)
        } else {
            trips[index].plates.remove(normalised)
        }
        return seen
    }

    // MARK: - Stats

    /// Every plate ever spotted, across all stored trips.
    var allTimePlates: Set<String> {
        trips.reduce(into: Set<String>()) { $0.formUnion($1.plates) }
    }

    var allTimeCount: Int { allTimePlates.count }

    /// Points for every distinct plate ever spotted, scored once each.
    var allTimePoints: Int { PlatePoints.total(for: allTimePlates) }

    var bestTrip: Trip? {
        trips.max(by: { $0.spottedCount < $1.spottedCount })
    }

    var completedTripCount: Int {
        trips.filter(\.isComplete).count
    }

    static func fallbackName(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "MMM d"
        return "\(formatter.string(from: date)) trip"
    }

    // MARK: - Codable

    private enum CodingKeys: String, CodingKey {
        case version, trips
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        version = (try? container.decode(Int.self, forKey: .version)) ?? TripLibrary.currentVersion
        let decoded = (try? container.decode([Trip].self, forKey: .trips)) ?? []
        trips = TripLibrary.ordered(decoded)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(TripLibrary.currentVersion, forKey: .version)
        try container.encode(trips, forKey: .trips)
    }
}
