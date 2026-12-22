import SwiftUI

@main
struct PlateTripApp: App {
    @StateObject private var store = GameStore()

    var body: some Scene {
        WindowGroup {
            TripListView()
                .environmentObject(store)
        }
    }
}
