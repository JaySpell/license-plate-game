import Foundation

/// The 51 plates you can spot: 50 states plus the District of Columbia.
///
/// Codes are the standard two-letter postal abbreviations, which is also what
/// is printed on a plate. Nothing here talks to a network — the list is a
/// compile-time constant so the app works with the phone in airplane mode.
enum PlateCatalog {

    enum Region: String, CaseIterable, Codable, Identifiable {
        case northeast
        case midwest
        case south
        case west
        case district

        var id: String { rawValue }

        var title: String {
            switch self {
            case .northeast: return "Northeast"
            case .midwest:   return "Midwest"
            case .south:     return "South"
            case .west:      return "West"
            case .district:  return "DC"
            }
        }
    }

    struct Plate: Identifiable, Hashable {
        let code: String
        let name: String
        let region: Region
        var id: String { code }
    }

    /// Census-style regions, so the filter buttons mean something familiar.
    static let plates: [Plate] = [
        // Northeast
        Plate(code: "CT", name: "Connecticut", region: .northeast),
        Plate(code: "ME", name: "Maine", region: .northeast),
        Plate(code: "MA", name: "Massachusetts", region: .northeast),
        Plate(code: "NH", name: "New Hampshire", region: .northeast),
        Plate(code: "RI", name: "Rhode Island", region: .northeast),
        Plate(code: "VT", name: "Vermont", region: .northeast),
        Plate(code: "NJ", name: "New Jersey", region: .northeast),
        Plate(code: "NY", name: "New York", region: .northeast),
        Plate(code: "PA", name: "Pennsylvania", region: .northeast),

        // Midwest
        Plate(code: "IL", name: "Illinois", region: .midwest),
        Plate(code: "IN", name: "Indiana", region: .midwest),
        Plate(code: "MI", name: "Michigan", region: .midwest),
        Plate(code: "OH", name: "Ohio", region: .midwest),
        Plate(code: "WI", name: "Wisconsin", region: .midwest),
        Plate(code: "IA", name: "Iowa", region: .midwest),
        Plate(code: "KS", name: "Kansas", region: .midwest),
        Plate(code: "MN", name: "Minnesota", region: .midwest),
        Plate(code: "MO", name: "Missouri", region: .midwest),
        Plate(code: "NE", name: "Nebraska", region: .midwest),
        Plate(code: "ND", name: "North Dakota", region: .midwest),
        Plate(code: "SD", name: "South Dakota", region: .midwest),

        // South
        Plate(code: "DE", name: "Delaware", region: .south),
        Plate(code: "FL", name: "Florida", region: .south),
        Plate(code: "GA", name: "Georgia", region: .south),
        Plate(code: "MD", name: "Maryland", region: .south),
        Plate(code: "NC", name: "North Carolina", region: .south),
        Plate(code: "SC", name: "South Carolina", region: .south),
        Plate(code: "VA", name: "Virginia", region: .south),
        Plate(code: "WV", name: "West Virginia", region: .south),
        Plate(code: "AL", name: "Alabama", region: .south),
        Plate(code: "KY", name: "Kentucky", region: .south),
        Plate(code: "MS", name: "Mississippi", region: .south),
        Plate(code: "TN", name: "Tennessee", region: .south),
        Plate(code: "AR", name: "Arkansas", region: .south),
        Plate(code: "LA", name: "Louisiana", region: .south),
        Plate(code: "OK", name: "Oklahoma", region: .south),
        Plate(code: "TX", name: "Texas", region: .south),

        // West
        Plate(code: "AZ", name: "Arizona", region: .west),
        Plate(code: "CO", name: "Colorado", region: .west),
        Plate(code: "ID", name: "Idaho", region: .west),
        Plate(code: "MT", name: "Montana", region: .west),
        Plate(code: "NV", name: "Nevada", region: .west),
        Plate(code: "NM", name: "New Mexico", region: .west),
        Plate(code: "UT", name: "Utah", region: .west),
        Plate(code: "WY", name: "Wyoming", region: .west),
        Plate(code: "AK", name: "Alaska", region: .west),
        Plate(code: "CA", name: "California", region: .west),
        Plate(code: "HI", name: "Hawaii", region: .west),
        Plate(code: "OR", name: "Oregon", region: .west),
        Plate(code: "WA", name: "Washington", region: .west),

        // Federal district
        Plate(code: "DC", name: "District of Columbia", region: .district),
    ]

    static let totalCount = plates.count

    private static let byCode: [String: Plate] =
        Dictionary(uniqueKeysWithValues: plates.map { ($0.code, $0) })

    static func plate(for code: String) -> Plate? {
        byCode[code.uppercased()]
    }

    static func isKnown(_ code: String) -> Bool {
        byCode[code.uppercased()] != nil
    }

    /// Keeps any set of codes honest: unknown codes are dropped, known ones are
    /// normalised to upper case. Used when loading a file that may predate a
    /// catalog change.
    static func sanitized(_ codes: Set<String>) -> Set<String> {
        var result: Set<String> = []
        for code in codes where isKnown(code) {
            result.insert(code.uppercased())
        }
        return result
    }

    static func plates(in region: Region) -> [Plate] {
        plates.filter { $0.region == region }
    }
}
