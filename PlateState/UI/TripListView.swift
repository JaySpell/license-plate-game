import SwiftUI

/// Home screen: the ten stored trips plus an all-time tally.
struct TripListView: View {
    @EnvironmentObject private var store: GameStore
    @State private var showingNewTrip = false

    var body: some View {
        NavigationStack {
            List {
                if store.trips.isEmpty {
                    Section { emptyState }
                } else {
                    Section { allTimeCard }
                    Section("Trips") {
                        ForEach(store.trips) { trip in
                            NavigationLink {
                                TripDetailView(tripID: trip.id)
                            } label: {
                                TripRow(trip: trip)
                            }
                        }
                        .onDelete(perform: deleteTrips)
                    }
                }
                Section { footer }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Plate State")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingNewTrip = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("New trip")
                }
            }
            .sheet(isPresented: $showingNewTrip) {
                NewTripSheet()
                    .environmentObject(store)
            }
            .alert("Trips are capped at ten",
                   isPresented: evictionAlertBinding,
                   presenting: store.evictionNotice) { _ in
                Button("OK", role: .cancel) { store.evictionNotice = nil }
            } message: { notice in
                Text("“\(notice.droppedTripName)” dropped off the list to make room. Only the ten most recent trips are kept on this phone.")
            }
        }
    }

    // MARK: - Sections

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "car.fill")
                .font(.system(size: 34))
                .foregroundColor(.accentColor)
            Text("No trips yet")
                .font(.headline)
            Text("Start a trip, then tap each plate you spot along the way. Fifty states and DC — the whole set fits in one grid.")
                .font(.footnote)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            Button {
                showingNewTrip = true
            } label: {
                Label("Start a trip", systemImage: "plus.circle.fill")
                    .font(.subheadline.weight(.semibold))
            }
            .buttonStyle(.borderless)
            .padding(.top, 2)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
    }

    private var allTimeCard: some View {
        HStack(spacing: 16) {
            ZStack {
                ProgressRing(progress: allTimeProgress, lineWidth: 9)
                    .frame(width: 76, height: 76)
                VStack(spacing: 0) {
                    Text("\(store.allTimeCount)")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .monospacedDigit()
                    Text("of \(PlateCatalog.totalCount)")
                        .font(.system(size: 10))
                        .foregroundColor(.secondary)
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("All-time")
                    .font(.subheadline.weight(.semibold))
                Text("\(PlateCatalog.totalCount - store.allTimeCount) plates still to spot across every trip.")
                    .font(.footnote)
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 9))
                        .foregroundColor(.orange)
                    Text("\(store.allTimePoints) of \(PlatePoints.maxPoints) points")
                        .monospacedDigit()
                }
                .font(.caption)
                .foregroundColor(.secondary)
                if let best = store.bestTrip, best.spottedCount > 0 {
                    Text("Best trip: \(best.name) · \(best.spottedCount)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 6)
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 7) {
            Label("Everything stays on this iPhone", systemImage: "iphone")
            Label("No account, no network, no tracking", systemImage: "wifi.slash")
            Label("Stored in \(StorageSize.text(for: store.storage.byteCount))", systemImage: "internaldrive")
            Text("Ten trips max. Starting an eleventh closes out the oldest — after that, swiping a trip away is permanent.")
                .padding(.top, 2)
        }
        .font(.caption)
        .foregroundColor(.secondary)
    }

    // MARK: - Helpers

    private var allTimeProgress: Double {
        Double(store.allTimeCount) / Double(PlateCatalog.totalCount)
    }

    private var evictionAlertBinding: Binding<Bool> {
        Binding(
            get: { store.evictionNotice != nil },
            set: { isPresented in
                if !isPresented { store.evictionNotice = nil }
            }
        )
    }

    private func deleteTrips(at offsets: IndexSet) {
        let ids = offsets.map { store.trips[$0].id }
        for id in ids {
            store.delete(tripID: id)
        }
    }
}

// MARK: - Row

private struct TripRow: View {
    let trip: Trip

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                ProgressRing(progress: trip.completion,
                             lineWidth: 5,
                             tint: trip.isComplete ? .green : .accentColor)
                    .frame(width: 36, height: 36)
                Text("\(trip.spottedCount)")
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .monospacedDigit()
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(trip.name)
                    .font(.headline)
                    .lineLimit(1)
                Text("\(trip.startedOn.formatted(date: .abbreviated, time: .omitted)) · \(trip.spottedCount) of \(PlateCatalog.totalCount) plates · \(trip.points) pts")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer(minLength: 4)

            if trip.isComplete {
                Image(systemName: "checkmark.seal.fill")
                    .foregroundColor(.green)
                    .accessibilityLabel("Complete")
            }
        }
        .padding(.vertical, 4)
    }
}
