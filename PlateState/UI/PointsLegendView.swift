import SwiftUI

/// "How points work": the tier table, hardest first, so the reason a Hawaii
/// plate pays five and a California one pays one is visible in the app.
struct PointsLegendSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    intro
                    ForEach(PlatePoints.Tier.allCases.reversed()) { tier in
                        tierCard(tier)
                    }
                    footer
                }
                .padding(.horizontal)
                .padding(.top, 14)
                .padding(.bottom, 24)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Points")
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

    // MARK: - Pieces

    private var intro: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Every plate is worth between 1 and 5 points.")
                .font(.subheadline.weight(.semibold))
            Text("Points go up the harder a plate is to find. A plate seen anywhere pays least; one you might only ever see on that trip pays most. A full set is \(PlatePoints.maxPoints) points.")
                .font(.footnote)
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }

    private func tierCard(_ tier: PlatePoints.Tier) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Text("\(tier.points)")
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundColor(.white)
                    .frame(width: 30, height: 30)
                    .background(
                        RoundedRectangle(cornerRadius: 9, style: .continuous)
                            .fill(PlatePoints.color(for: tier))
                    )

                VStack(alignment: .leading, spacing: 1) {
                    Text(tier.title)
                        .font(.subheadline.weight(.semibold))
                    Text("\(tier.points) point\(tier.points == 1 ? "" : "s") per plate")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer(minLength: 0)
            }

            Text(tier.explanation)
                .font(.footnote)
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            Text(PlatePoints.plates(in: tier).map(\.code).joined(separator: " · "))
                .font(.caption.weight(.medium))
                .foregroundColor(.primary.opacity(0.75))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
        )
        .accessibilityElement(children: .combine)
    }

    private var footer: some View {
        Text("Points are worked out from the plates on a trip, so they follow the grid: un-spot a plate and its points come off. The all-time figure counts each plate once, however many trips it shows up on.")
            .font(.caption)
            .foregroundColor(.secondary)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 2)
    }
}

extension PlatePoints {
    /// One colour per tier, hotter as the plate gets rarer.
    static func color(for tier: Tier) -> Color {
        switch tier {
        case .everyDay:    return Color(red: 0.36, green: 0.45, blue: 0.55)
        case .uncommon:    return Color(red: 0.20, green: 0.47, blue: 0.62)
        case .rare:        return Color(red: 0.13, green: 0.48, blue: 0.45)
        case .farOff:      return Color(red: 0.72, green: 0.42, blue: 0.16)
        case .onceInATrip: return Color(red: 0.74, green: 0.24, blue: 0.28)
        }
    }
}
