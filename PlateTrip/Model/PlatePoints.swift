import Foundation

/// What one plate is worth when you spot it.
///
/// Scoring is by how unlikely a plate is to turn up in everyday traffic, not by
/// mile driven. A Hawaii or Alaska plate is close to never seen on the mainland,
/// so it pays the most; DC, Wyoming and Vermont are a handful of cars in a day;
/// and a California or Texas plate is on every other vehicle, so it pays least.
///
/// The table is keyed by plate code, which makes points a property of the place
/// rather than of the user's luck on a given drive — the same plate is always
/// worth the same, and a saved trip needs no extra data to know its score.
enum PlatePoints {

    /// How hard a plate is to find, from "everywhere" to "once in a trip".
    enum Tier: Int, CaseIterable, Identifiable {
        case everyDay = 1
        case uncommon = 2
        case rare = 3
        case farOff = 4
        case onceInATrip = 5

        var id: Int { rawValue }
        var points: Int { rawValue }

        var title: String {
            switch self {
            case .everyDay:    return "Everyday"
            case .uncommon:    return "Uncommon"
            case .rare:        return "Rare"
            case .farOff:      return "Far from home"
            case .onceInATrip: return "Once in a trip"
            }
        }

        var explanation: String {
            switch self {
            case .everyDay:
                return "Big states whose plates turn up on almost any highway."
            case .uncommon:
                return "Common enough to see, but only if you are looking."
            case .rare:
                return "Small populations, spread out — a sighting is a good moment."
            case .farOff:
                return "Distinctive plates from places most cars never leave."
            case .onceInATrip:
                return "Islands and the far north. One sighting makes the whole trip."
            }
        }
    }

    /// The single source of truth: one line per tier, every catalog code listed
    /// exactly once. `unassigned()` is checked by tools/verify so a plate added
    /// to the catalog without a value fails the build instead of scoring zero.
    private static let codesByTier: [(Tier, [String])] = [
        (Tier.everyDay, [
            "CA", "TX", "FL", "NY", "PA", "OH", "IL", "MI", "GA", "NC", "NJ", "VA",
            "WA", "AZ", "MA", "TN", "IN", "MO", "MD", "WI", "CO", "MN", "SC", "AL",
        ]),
        (Tier.uncommon, [
            "LA", "KY", "OR", "OK", "CT", "UT", "IA", "NV", "AR", "MS", "KS", "NM", "NE",
        ]),
        (Tier.rare, [
            "WV", "ID", "NH", "ME", "MT", "RI", "DE", "SD", "ND",
        ]),
        (Tier.farOff, [
            "VT", "WY", "DC",
        ]),
        (Tier.onceInATrip, [
            "AK", "HI",
        ]),
    ]

    private static let table: [String: Tier] =
        Dictionary(uniqueKeysWithValues: codesByTier.flatMap { tier, codes in
            codes.map { ($0, tier) }
        })

    /// Points for one plate code; unknown codes are worth nothing.
    static func points(for code: String) -> Int {
        tier(for: code)?.points ?? 0
    }

    static func tier(for code: String) -> Tier? {
        table[code.uppercased()]
    }

    /// Points for a set of codes (a trip's plates, or the all-time union).
    static func total(for codes: Set<String>) -> Int {
        codes.reduce(0) { $0 + points(for: $1) }
    }

    static func plates(in tier: Tier) -> [PlateCatalog.Plate] {
        PlateCatalog.plates.filter { table[$0.code] == tier }
    }

    /// The whole catalog itself: the most a single trip can score.
    static let maxPoints: Int = total(for: Set(PlateCatalog.plates.map(\.code)))

    /// Catalog codes with no tier — expected to be empty.
    static func unassigned() -> [String] {
        PlateCatalog.plates.map(\.code).filter { table[$0] == nil }
    }
}

extension PlateCatalog.Plate {
    /// What this plate pays when you spot it.
    var points: Int { PlatePoints.points(for: code) }

    var pointTier: PlatePoints.Tier? { PlatePoints.tier(for: code) }
}
