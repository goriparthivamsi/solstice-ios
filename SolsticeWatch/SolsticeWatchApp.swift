import SwiftUI

@main
struct SolsticeWatchApp: App {
    @State private var client = WatchConnectivityClient()

    var body: some Scene {
        WindowGroup {
            WatchFocusView()
                .environment(client)
        }
    }
}
