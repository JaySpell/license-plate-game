import SwiftUI

/// The fact screen for one plate: nickname, motto, bird, capital, statehood,
/// presidents born there, and a couple of factoids.
///
/// Shown automatically the moment a plate is checked off, and reachable later
/// from the trip screen's menu or a long press on a tile.
struct StateFactsSheet: View {
    let plate: PlateCatalog.Plate
    var isNewlySpotted: Bool = false

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            StateFactsContent(plate: plate, isNewlySpotted: isNewlySpotted)
                .navigationTitle(plate.name)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { dismiss() }
                    }
                }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
}

/// The scrollable body, reused by the sheet and by the browse-everything list.
struct StateFactsContent: View {
    let plate: PlateCatalog.Plate
    var isNewlySpotted: Bool = false

    private var facts: StateFacts? { StateFactsCatalog.facts(for: plate.code) }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                header
                if let facts {
                    basicsCard(facts)
                    presidentsCard(facts)
                    factoidsCard(facts)
                } else {
                    Text("No notes for this one yet.")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.horizontal)
            .padding(.top, 14)
            .padding(.bottom, 24)
        }
        .background(Color(.systemGroupedBackground))
    }

    // MARK: - Header

    private var header: some View {
        VStack(spacing: 8) {
            Text(plate.code)
                .font(.system(size: 44, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(plate.region.tint)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.35), lineWidth: 2)
                        .padding(5)
                )

            Text(plate.name)
                .font(.title3.weight(.semibold))

            if let facts {
                Text(facts.nickname)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }

            if let tier = plate.pointTier {
                HStack(spacing: 5) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 9))
                    Text("\(isNewlySpotted ? "+" : "")\(plate.points) point\(plate.points == 1 ? "" : "s") · \(tier.title)")
                        .font(.caption.weight(.semibold))
                        .monospacedDigit()
                }
                .foregroundColor(.orange)
                .accessibilityLabel("\(plate.name) is worth \(plate.points) point\(plate.points == 1 ? "" : "s"), \(tier.title)")
            }

            if isNewlySpotted {
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.seal.fill")
                    Text("Spotted")
                        .font(.caption.weight(.semibold))
                        .textCase(.uppercase)
                        .tracking(0.6)
                }
                .foregroundColor(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(Capsule().fill(Color.green))
                .padding(.top, 2)
                .accessibilityLabel("Just spotted")
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.bottom, 4)
    }

    // MARK: - Cards

    private func basicsCard(_ facts: StateFacts) -> some View {
        card {
            if !facts.summary.isEmpty {
                Text(facts.summary)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Divider().padding(.vertical, 2)
            }
            FactsRow(symbol: "quote.bubble",
                     label: "Motto",
                     value: facts.motto,
                     note: facts.mottoTranslation.isEmpty ? nil : "“\(facts.mottoTranslation)”")
            Divider()
            FactsRow(symbol: "bird", label: "State bird", value: facts.bird)
            Divider()
            FactsRow(symbol: "building.columns", label: "Capital", value: facts.capital)
            Divider()
            FactsRow(symbol: "calendar", label: "Admitted", value: facts.admissionText)
        }
    }

    private func presidentsCard(_ facts: StateFacts) -> some View {
        card {
            HStack(spacing: 8) {
                Image(systemName: "person.2.fill")
                    .font(.footnote)
                    .foregroundColor(plate.region.tint)
                Text("Presidents")
                    .font(.footnote.weight(.semibold))
                    .textCase(.uppercase)
                    .tracking(0.5)
                    .foregroundColor(.secondary)
                Spacer(minLength: 0)
                if !facts.presidents.isEmpty {
                    Text("\(facts.presidents.count)")
                        .font(.caption.weight(.semibold))
                        .monospacedDigit()
                        .foregroundColor(.secondary)
                }
            }

            if facts.presidents.isEmpty {
                Text("No U.S. president was born here.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            } else {
                Text("Born in \(plate.name)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                ForEach(facts.presidents, id: \.self) { name in
                    HStack(spacing: 8) {
                        Image(systemName: "circle.fill")
                            .font(.system(size: 4))
                            .foregroundColor(plate.region.tint)
                        Text(name)
                            .font(.subheadline)
                    }
                }
            }
        }
    }

    private func factoidsCard(_ facts: StateFacts) -> some View {
        card {
            HStack(spacing: 8) {
                Image(systemName: "sparkles")
                    .font(.footnote)
                    .foregroundColor(plate.region.tint)
                Text("Did you know")
                    .font(.footnote.weight(.semibold))
                    .textCase(.uppercase)
                    .tracking(0.5)
                    .foregroundColor(.secondary)
                Spacer(minLength: 0)
            }
            ForEach(facts.factoids, id: \.self) { fact in
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "circle.fill")
                        .font(.system(size: 4))
                        .foregroundColor(plate.region.tint)
                        .padding(.top, 6)
                    Text(fact)
                        .font(.subheadline)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private func card<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }
}

// MARK: - Row

private struct FactsRow: View {
    let symbol: String
    let label: String
    let value: String
    var note: String? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: symbol)
                .font(.footnote)
                .foregroundColor(.secondary)
                .frame(width: 18)
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(value)
                    .font(.subheadline.weight(.medium))
                    .fixedSize(horizontal: false, vertical: true)
                if let note {
                    Text(note)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .italic()
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
    }
}
