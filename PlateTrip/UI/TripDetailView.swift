import SwiftUI

/// The plate grid for one trip: tap a plate when you see it.
struct TripDetailView: View {
    let tripID: UUID

    @EnvironmentObject private var store: GameStore
    @Environment(\.dismiss) private var dismiss

    @State private var filter: PlateCatalog.Region?
    @State private var showingRename = false
    @State private var renameText = ""
    @State private var showingDeleteConfirm = false
    @State private var showingClearConfirm = false
    @State private var factsRoute: FactsRoute?

    private var trip: Trip? { store.trip(id: tripID) }

    /// One sheet, two things it can show. Two `.sheet` modifiers on the same
    /// view are unreliable on iOS 16, so the route picks what is presented.
    enum FactsRoute: Identifiable {
        case plate(PlateCatalog.Plate, newlySpotted: Bool)
        case index
        case scoring

        var id: String {
            switch self {
            case .plate(let plate, let newlySpotted): return "\(plate.code)-\(newlySpotted)"
            case .index: return "index"
            case .scoring: return "scoring"
            }
        }
    }

    var body: some View {
        Group {
            if let trip {
                content(for: trip)
            } else {
                missingView
            }
        }
        .navigationTitle(trip?.name ?? "Trip")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button {
                        renameText = trip?.name ?? ""
                        showingRename = true
                    } label: {
                        Label("Rename trip", systemImage: "pencil")
                    }
                    Button {
                        showingClearConfirm = true
                    } label: {
                        Label("Clear all plates", systemImage: "arrow.counterclockwise")
                    }
                    Button {
                        factsRoute = .index
                    } label: {
                        Label("State facts", systemImage: "book")
                    }
                    Button {
                        factsRoute = .scoring
                    } label: {
                        Label("How points work", systemImage: "star")
                    }
                    Divider()
                    Button(role: .destructive) {
                        showingDeleteConfirm = true
                    } label: {
                        Label("Delete trip", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
                .accessibilityLabel("Trip options")
            }
        }
        .alert("Rename trip", isPresented: $showingRename) {
            TextField("Trip name", text: $renameText)
            Button("Cancel", role: .cancel) {}
            Button("Save") {
                store.rename(tripID: tripID, to: renameText)
            }
        } message: {
            Text("Something you'll recognise later, like “Thanksgiving drive”.")
        }
        .confirmationDialog("Delete this trip?",
                            isPresented: $showingDeleteConfirm,
                            titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                store.delete(tripID: tripID)
                dismiss()
            }
            Button("Keep it", role: .cancel) {}
        } message: {
            Text("The plates spotted on this trip are lost. There is no undo.")
        }
        .confirmationDialog("Clear every plate on this trip?",
                            isPresented: $showingClearConfirm,
                            titleVisibility: .visible) {
            Button("Clear plates", role: .destructive) {
                store.clearPlates(in: tripID)
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Keeps the trip, empties the grid. There is no undo.")
        }
        .sheet(item: $factsRoute) { route in
            switch route {
            case .plate(let plate, let newlySpotted):
                StateFactsSheet(plate: plate, isNewlySpotted: newlySpotted)
            case .index:
                StateFactsIndexView()
            case .scoring:
                PointsLegendSheet()
            }
        }
    }

    // MARK: - Content

    private func content(for trip: Trip) -> some View {
        ScrollView {
            VStack(spacing: 18) {
                header(for: trip)
                filterBar
                grid(for: trip)
                if trip.isComplete {
                    completionBanner
                }
                Text("Tap a plate when you see it. Tap again if you tapped by mistake.")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .padding(.top, 2)
            }
            .padding(.vertical, 16)
        }
        .background(Color(.systemGroupedBackground))
    }

    private func header(for trip: Trip) -> some View {
        HStack(spacing: 16) {
            ZStack {
                ProgressRing(progress: trip.completion,
                             lineWidth: 10,
                             tint: trip.isComplete ? .green : .accentColor)
                    .frame(width: 88, height: 88)
                VStack(spacing: 0) {
                    Text(trip.percentText)
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                    Text("done")
                        .font(.system(size: 10))
                        .foregroundColor(.secondary)
                }
            }

            VStack(alignment: .leading, spacing: 5) {
                Text(trip.name)
                    .font(.title3.weight(.semibold))
                    .lineLimit(2)
                Text(trip.startedOn.formatted(date: .complete, time: .omitted))
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text("\(trip.spottedCount) of \(PlateCatalog.totalCount) plates")
                    .font(.subheadline.weight(.medium))
                    .monospacedDigit()
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 10))
                        .foregroundColor(.orange)
                    Text("\(trip.points) of \(PlatePoints.maxPoints) points")
                        .font(.caption.weight(.semibold))
                        .monospacedDigit()
                        .foregroundColor(.secondary)
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel("\(trip.points) of \(PlatePoints.maxPoints) points")
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
        )
        .padding(.horizontal)
    }

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterChip(title: "All \(PlateCatalog.totalCount)",
                           tint: .accentColor,
                           isSelected: filter == nil) {
                    filter = nil
                }
                ForEach(regionsInUse) { region in
                    FilterChip(title: region.title,
                               tint: region.tint,
                               isSelected: filter == region) {
                        filter = (filter == region) ? nil : region
                    }
                }
            }
            .padding(.horizontal)
        }
    }

    private func grid(for trip: Trip) -> some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 78, maximum: 130), spacing: 9)],
                  spacing: 9) {
            ForEach(visiblePlates) { plate in
                PlateTile(plate: plate, isSpotted: trip.hasSpotted(plate.code)) {
                    toggle(plate)
                }
                .contextMenu {
                    Button {
                        factsRoute = .plate(plate, newlySpotted: false)
                    } label: {
                        Label("State facts", systemImage: "book")
                    }
                }
            }
        }
        .padding(.horizontal)
    }

    private var completionBanner: some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark.seal.fill")
            Text("Full set — all \(PlateCatalog.totalCount) plates, \(PlatePoints.maxPoints) points")
                .font(.subheadline.weight(.semibold))
        }
        .foregroundColor(.white)
        .padding(12)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.green)
        )
        .padding(.horizontal)
        .accessibilityElement(children: .combine)
    }

    private var missingView: some View {
        VStack(spacing: 10) {
            Image(systemName: "car")
                .font(.system(size: 30))
                .foregroundColor(.secondary)
            Text("This trip is no longer stored.")
                .font(.headline)
            Button("Back to trips") { dismiss() }
                .buttonStyle(.borderless)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
    }

    // MARK: - Actions

    private func toggle(_ plate: PlateCatalog.Plate) {
        let becameSpotted = store.toggle(code: plate.code, in: tripID)
        guard becameSpotted == true else { return }

        if store.trip(id: tripID)?.isComplete == true {
            Haptics.success()
        } else {
            Haptics.tap()
        }

        // Spotting a plate is the reward moment: show what you just found.
        factsRoute = .plate(plate, newlySpotted: true)
    }

    // MARK: - Derived

    private var regionsInUse: [PlateCatalog.Region] {
        PlateCatalog.Region.allCases.filter { !PlateCatalog.plates(in: $0).isEmpty }
    }

    private var visiblePlates: [PlateCatalog.Plate] {
        guard let filter else { return PlateCatalog.plates }
        return PlateCatalog.plates(in: filter)
    }
}
