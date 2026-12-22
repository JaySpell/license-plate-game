import Foundation

/// One car trip and the plates spotted on it.
///
/// Deliberately small: an id, a name, a start date, and a set of plate codes.
/// Sets of codes mean a plate can only ever be spotted once per trip, so no
/// de-duplication logic is needed anywhere else.
struct Trip: Codable, Identifiable, Equatable, Hashable {
    var id: UUID
    var name: String
    var startedOn: Date
    /// Plate codes (e.g. "TX") confirmed on this trip.
    var plates: Set<String>

    init(id: UUID = UUID(), name: String, startedOn: Date = Date(), plates: Set<String> = []) {
        self.id = id
        self.name = name
        self.startedOn = startedOn
        self.plates = PlateCatalog.sanitized(plates)
    }

    var spottedCount: Int { plates.count }

    /// Total points for the plates on this trip. Derived, never stored: the
    /// values live in `PlatePoints`, so an old save file scores correctly too.
    var points: Int { PlatePoints.total(for: plates) }

    var isComplete: Bool { plates.count >= PlateCatalog.totalCount }

    /// 0.0 ... 1.0, for progress rings and bars.
    var completion: Double {
        let total = Double(PlateCatalog.totalCount)
        guard total > 0 else { return 0 }
        return min(1, Double(plates.count) / total)
    }

    var percentText: String {
        "\(Int((completion * 100).rounded()))%"
    }

    func hasSpotted(_ code: String) -> Bool {
        plates.contains(code.uppercased())
    }

    // MARK: - Codable
    //
    // Hand-written so a file written by an older build (missing keys) still
    // loads instead of throwing away the user's trip history.

    private enum CodingKeys: String, CodingKey {
        case id, name, startedOn, plates
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = (try? container.decode(UUID.self, forKey: .id)) ?? UUID()
        name = (try? container.decode(String.self, forKey: .name)) ?? "Trip"
        startedOn = (try? container.decode(Date.self, forKey: .startedOn)) ?? Date(timeIntervalSince1970: 0)
        let codes = (try? container.decode([String].self, forKey: .plates)) ?? []
        plates = PlateCatalog.sanitized(Set(codes))
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encode(startedOn, forKey: .startedOn)
        try container.encode(plates.sorted(), forKey: .plates)
    }
}
