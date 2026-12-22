import SwiftUI

/// One plate in the grid. Tapping flips it between "not spotted" and "spotted".
struct PlateTile: View {
    let plate: PlateCatalog.Plate
    let isSpotted: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 3) {
                Text(plate.code)
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                Text(plate.name)
                    .font(.system(size: 9, weight: .medium))
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
                    .opacity(0.85)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 62)
            .foregroundColor(isSpotted ? .white : plate.region.tint)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(isSpotted ? plate.region.tint : plate.region.tint.opacity(0.10))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(plate.region.tint.opacity(isSpotted ? 0 : 0.30), lineWidth: 1)
            )
            .overlay(alignment: .topLeading) {
                Text("\(plate.points)")
                    .font(.system(size: 9, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundColor(isSpotted ? .white.opacity(0.9) : plate.region.tint)
                    .padding(.horizontal, 5)
                    .padding(.vertical, 2)
                    .background(
                        Capsule().fill(isSpotted ? Color.white.opacity(0.18)
                                                 : plate.region.tint.opacity(0.14))
                    )
                    .padding(4)
                    .accessibilityHidden(true)
            }
            .overlay(alignment: .topTrailing) {
                if isSpotted {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.white.opacity(0.9))
                        .padding(5)
                }
            }
            .scaleEffect(isSpotted ? 1.0 : 0.985)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: isSpotted)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(plate.name), \(plate.code), worth \(plate.points) point\(plate.points == 1 ? "" : "s")")
        .accessibilityValue(isSpotted ? "Spotted" : "Not spotted")
        .accessibilityHint("Double-tap to toggle. Long-press for state facts.")
    }
}
