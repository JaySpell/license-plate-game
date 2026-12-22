import SwiftUI

// MARK: - Region colours

extension PlateCatalog.Region {
    /// One stable colour per region so the grid reads at a glance.
    var tint: Color {
        switch self {
        case .northeast: return Color(red: 0.24, green: 0.36, blue: 0.70)
        case .midwest:   return Color(red: 0.78, green: 0.46, blue: 0.16)
        case .south:     return Color(red: 0.68, green: 0.25, blue: 0.30)
        case .west:      return Color(red: 0.13, green: 0.48, blue: 0.45)
        case .district:  return Color(red: 0.36, green: 0.36, blue: 0.42)
        }
    }
}

// MARK: - Progress ring

struct ProgressRing: View {
    let progress: Double
    var lineWidth: CGFloat = 8
    var tint: Color = .accentColor

    var body: some View {
        ZStack {
            Circle()
                .stroke(tint.opacity(0.15), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: max(0.002, min(1, progress)))
                .stroke(tint, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeOut(duration: 0.3), value: progress)
        }
        .accessibilityHidden(true)
    }
}

// MARK: - Small pieces

struct FilterChip: View {
    let title: String
    let tint: Color
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .foregroundColor(isSelected ? .white : tint)
                .background(
                    Capsule().fill(isSelected ? tint : tint.opacity(0.12))
                )
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }
}

/// Friendly byte count for the "this is all it stores" line.
enum StorageSize {
    static func text(for bytes: Int) -> String {
        guard bytes > 0 else { return "no data yet" }
        return ByteCountFormatter.string(fromByteCount: Int64(bytes), countStyle: .file)
    }
}
