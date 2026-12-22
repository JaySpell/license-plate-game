import SwiftUI

/// Minimal "name it and go" sheet. One field, one button — nothing to configure.
struct NewTripSheet: View {
    @EnvironmentObject private var store: GameStore
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @FocusState private var nameFocused: Bool

    var body: some View {
        NavigationStack {
            Form {
                Section("Trip name") {
                    TextField("Thanksgiving drive", text: $name)
                        .focused($nameFocused)
                        .submitLabel(.done)
                        .onSubmit(create)
                }

                Section {
                    Text(store.isFull
                         ? "You already hold \(TripLibrary.maxTrips) trips. Starting this one drops “\(oldestName)” off the list."
                         : "You can hold \(TripLibrary.maxTrips) trips — \(store.remainingSlots) slot\(store.remainingSlots == 1 ? "" : "s") left.")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("New trip")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Start", action: create)
                }
            }
            .onAppear {
                if name.isEmpty {
                    name = TripLibrary.fallbackName(for: Date())
                }
                nameFocused = true
            }
        }
    }

    private var oldestName: String {
        store.trips.last?.name ?? "the oldest trip"
    }

    private func create() {
        store.addTrip(named: name)
        dismiss()
    }
}
