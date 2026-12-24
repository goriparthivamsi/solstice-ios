import SwiftData
import SwiftUI

@main
struct SolsticeApp: App {
    @Environment(\.scenePhase) private var scenePhase
    @State private var timerStore = FocusTimerStore()
    @State private var soundEngine = SpatialSoundscapeEngine()

    let modelContainer: ModelContainer = {
        let schema = Schema([FocusSession.self])
        // Local-first SwiftData store with automatic CloudKit container opt-in when entitlements are configured.
        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false,
            cloudKitDatabase: .automatic
        )
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            // Graceful fallback to local-only store if CloudKit container isn't provisioned yet in Simulator.
            let localOnly = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false, cloudKitDatabase: .none)
            guard let fallback = try? ModelContainer(for: schema, configurations: [localOnly]) else {
                fatalError("Failed to initialize Solstice SwiftData ModelContainer: \(error)")
            }
            return fallback
        }
    }()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environment(timerStore)
                .environment(soundEngine)
                .preferredColorScheme(.dark)
        }
        .modelContainer(modelContainer)
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                timerStore.reconcileExternalLiveActivityAction()
            }
        }
    }
}
