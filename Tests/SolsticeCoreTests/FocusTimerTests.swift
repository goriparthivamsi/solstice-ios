import Foundation
import Testing
#if canImport(SolsticeCore)
@testable import SolsticeCore
#elseif canImport(Solstice)
@testable import Solstice
#endif

@Suite("SyncPayload & Progress Math")
struct SyncPayloadTests {
    @Test("Progress clamps cleanly between 0 and 1")
    func progressClamping() {
        let initial = SyncPayload(totalDurationSeconds: 1500, remainingSeconds: 1500)
        #expect(initial.progress == 0.0)

        let halfway = SyncPayload(totalDurationSeconds: 1500, remainingSeconds: 750)
        #expect(abs(halfway.progress - 0.5) < 0.0001)

        let complete = SyncPayload(totalDurationSeconds: 1500, remainingSeconds: 0)
        #expect(complete.progress == 1.0)
    }

    @Test("Dictionary round-trip preserves WatchConnectivity fields")
    func dictionaryRoundTrip() {
        let original = SyncPayload(
            command: .start,
            isRunning: true,
            sessionTitle: "Deep Work",
            phaseRawValue: "twilight",
            totalDurationSeconds: 2700,
            remainingSeconds: 1458,
            completedMinutesToday: 65,
            energyPercent: 84,
            sessionIndex: 2,
            sessionTotal: 4
        )
        let dict = original.toDictionary()
        let decoded = SyncPayload.from(dictionary: dict)

        #expect(decoded?.command == .start)
        #expect(decoded?.isRunning == true)
        #expect(decoded?.sessionTitle == "Deep Work")
        #expect(decoded?.phaseRawValue == "twilight")
        #expect(decoded?.completedMinutesToday == 65)
        #expect(decoded?.energyPercent == 84)
        #expect(decoded?.sessionIndex == 2)
        #expect(decoded?.sessionTotal == 4)
    }

    @Test("End command encodes and decodes cleanly")
    func endCommandRoundTrip() {
        let payload = SyncPayload(command: .end, isRunning: false)
        let decoded = SyncPayload.from(dictionary: payload.toDictionary())
        #expect(decoded?.command == .end)
        #expect(decoded?.isRunning == false)
    }

    @Test("SharedTimerSnapshot calculates remaining seconds accurately while running and paused")
    func sharedSnapshotTiming() {
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let running = SharedTimerSnapshot(
            isRunning: true,
            endDate: now.addingTimeInterval(600),
            remainingSeconds: 900,
            totalDurationSeconds: 1200
        )
        #expect(abs(running.effectiveRemainingSeconds(at: now) - 600) < 0.01)

        let paused = SharedTimerSnapshot(
            isRunning: false,
            endDate: now.addingTimeInterval(600),
            remainingSeconds: 900,
            totalDurationSeconds: 1200
        )
        #expect(abs(paused.effectiveRemainingSeconds(at: now) - 900) < 0.01)
    }
}

#if canImport(Solstice)
@Suite("Audio & Focus Lifecycle Safety")
struct FocusLifecycleSafetyTests {
    @MainActor
    @Test("SpatialSoundscapeEngine renders on CoreAudio thread without MainActor crash")
    func soundEngineStartStopSafety() async throws {
        let engine = SpatialSoundscapeEngine()
        engine.setVolume(0.7, for: .softRain)
        engine.setVolume(0.4, for: .warmVinyl)
        engine.start()
        try await Task.sleep(for: .milliseconds(350))
        engine.stop()
        #expect(engine.isPlaying == false)
    }

    @MainActor
    @Test("FocusTimerStore start, pause, resume, and end complete cleanly")
    func timerStartPauseEndLifecycle() async throws {
        let store = FocusTimerStore()
        store.hapticsEnabled = false
        store.launchQuickSession(title: "Deep Work", minutes: 45, modelContext: nil)
        #expect(store.isRunning == true)
        try await Task.sleep(for: .milliseconds(250))
        store.toggle(modelContext: nil)
        #expect(store.isRunning == false)
        store.toggle(modelContext: nil)
        #expect(store.isRunning == true)
        store.endSession(modelContext: nil)
        #expect(store.isRunning == false)
    }
}
#endif
