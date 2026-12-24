#if canImport(ActivityKit) && canImport(AppIntents) && os(iOS)
import ActivityKit
import AppIntents
import Foundation
import WidgetKit

/// Interactive Live Activity App Intent toggling pause/resume directly from the Dynamic Island
/// or Lock Screen without foregrounding Solstice.
struct TogglePauseFocusIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Pause or Resume Focus"
    static let description = IntentDescription("Pauses or resumes the active Solstice focus session.")

    func perform() async throws -> some IntentResult {
        var snapshot = SharedTimerStore.load()
        let now = Date.now

        if snapshot.isRunning {
            snapshot.remainingSeconds = snapshot.effectiveRemainingSeconds(at: now)
            snapshot.isRunning = false
        } else {
            let remaining = max(1, snapshot.remainingSeconds)
            snapshot.endDate = now.addingTimeInterval(remaining)
            snapshot.isRunning = true
        }
        snapshot.updatedAt = now
        SharedTimerStore.save(snapshot)
        SharedTimerStore.setPendingAction(.togglePause)
        SharedTimerStore.postDarwinActionNotification()

        for activity in Activity<FocusActivityAttributes>.activities {
            let updatedState = FocusActivityAttributes.ContentState(
                isRunning: snapshot.isRunning,
                endDate: snapshot.endDate,
                remainingSeconds: snapshot.remainingSeconds,
                totalSeconds: snapshot.totalDurationSeconds,
                phaseRawValue: snapshot.phaseRawValue,
                soundscapeLabel: snapshot.dominantSoundscape
            )
            let content = ActivityContent(
                state: updatedState,
                staleDate: snapshot.isRunning ? snapshot.endDate.addingTimeInterval(60) : nil
            )
            await activity.update(content)
        }

        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

/// Interactive Live Activity App Intent ending the active Solstice session directly from the Island.
struct EndFocusSessionIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "End Focus Session"
    static let description = IntentDescription("Ends the active Solstice focus session and dismisses the Live Activity.")

    func perform() async throws -> some IntentResult {
        var snapshot = SharedTimerStore.load()
        snapshot.isRunning = false
        snapshot.remainingSeconds = snapshot.totalDurationSeconds
        snapshot.updatedAt = .now
        SharedTimerStore.save(snapshot)
        SharedTimerStore.setPendingAction(.end)
        SharedTimerStore.postDarwinActionNotification()

        for activity in Activity<FocusActivityAttributes>.activities {
            let finalState = FocusActivityAttributes.ContentState(
                isRunning: false,
                endDate: .now,
                remainingSeconds: 0,
                totalSeconds: snapshot.totalDurationSeconds,
                phaseRawValue: snapshot.phaseRawValue,
                soundscapeLabel: snapshot.dominantSoundscape
            )
            let content = ActivityContent(state: finalState, staleDate: nil)
            await activity.end(content, dismissalPolicy: .immediate)
        }

        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}
#endif
