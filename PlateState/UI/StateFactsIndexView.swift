import SwiftUI

/// Browse every plate's facts, whether or not it has been spotted yet.
/// Reached from the trip screen's menu; the same content the check-off sheet shows.
struct StateFactsIndexView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var query = ""

    var body: some View {
        NavigationStack {
            List {
                ForEach(visibleRegions) { region in
                    Section(region.title) {
                        ForEach(matches(in: region)) { plate in
                            NavigationLink {
                                StateFactsContent(plate: plate)
                                    .navigationTitle(plate.name)
                                    .navigationBarTitleDisplayMode(.inline)
                            } label: {
                                row(for: plate)
                            }
                        }
                    }
                }
                if visibleRegions.isEmpty {
                    Section {
                        Text("Nothing matches “\(query)”.")
                            .font(.footnote)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("State facts")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $query, prompt: "State, bird, capital, president")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    // MARK: - Pieces

    private func row(for plate: PlateCatalog.Plate) -> some View {
        let facts = StateFactsCatalog.facts(for: plate.code)
        return HStack(spacing: 12) {
            Text(plate.code)
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .frame(width: 34, height: 24)
                .background(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(plate.region.tint)
                )
            VStack(alignment: .leading, spacing: 1) {
                Text(plate.name)
                    .font(.subheadline.weight(.medium))
                if let facts {
                    Text(facts.nickname)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
            }
        }
        .padding(.vertical, 1)
    }

    // MARK: - Filtering

    private var regions: [PlateCatalog.Region] {
        PlateCatalog.Region.allCases.filter { !PlateCatalog.plates(in: $0).isEmpty }
    }

    private var visibleRegions: [PlateCatalog.Region] {
        regions.filter { !matches(in: $0).isEmpty }
    }

    private func matches(in region: PlateCatalog.Region) -> [PlateCatalog.Plate] {
        let plates = PlateCatalog.plates(in: region)
        let needle = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !needle.isEmpty else { return plates }
        return plates.filter { plate in
            if plate.name.lowercased().contains(needle) { return true }
            if plate.code.lowercased() == needle { return true }
            guard let facts = StateFactsCatalog.facts(for: plate.code) else { return false }
            let haystack = ([facts.nickname, facts.capital, facts.bird, facts.motto, facts.summary]
                + facts.presidents + facts.factoids)
                .joined(separator: " ")
                .lowercased()
            return haystack.contains(needle)
        }
    }
}
