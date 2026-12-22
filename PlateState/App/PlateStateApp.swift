import SwiftUI

@main
struct PlateStateApp: App {
    @StateObject private var store = GameStore()

    var body: some Scene {
        WindowGroup {
            TripListView()
                .environmentObject(store)
        }
    }
}
