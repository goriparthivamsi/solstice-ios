#if canImport(ActivityKit) && os(iOS)
@preconcurrency import ActivityKit
#endif
import Foundation

/// Manages ActivityKit Live Activity lifecycle for Lock Screen, Dynamic Island, and StandBy.
@MainActor
final class LiveActivityController {
    func start(
        sessionTitle: String,
        remainingSeconds: TimeInterval,
        totalSeconds: TimeInterval,
        phase: CircadianPhase,
        soundscapeLabel: String
    ) {
        #if canImport(ActivityKit) && os(iOS)
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        if !Activity<FocusActivityAttributes>.activities.isEmpty {
            update(
                isRunning: true,
                remainingSeconds: remainingSeconds,
                totalSeconds: totalSeconds,
                phase: phase,
                soundscapeLabel: soundscapeLabel
            )
            return
        }

        let attributes = FocusActivityAttributes(sessionTitle: sessionTitle)
        let state = FocusActivityAttributes.ContentState(
            isRunning: true,
            endDate: Date().addingTimeInterval(remainingSeconds),
            remainingSeconds: remainingSeconds,
            totalSeconds: totalSeconds,
            phaseRawValue: phase.rawValue,
            soundscapeLabel: soundscapeLabel
        )
        let content = ActivityContent(state: state, staleDate: Date().addingTimeInterval(remainingSeconds + 60))
        _ = try? Activity.request(
            attributes: attributes,
            content: content,
            pushType: nil
        )
        #endif
    }

    func update(
        isRunning: Bool,
        remainingSeconds: TimeInterval,
        totalSeconds: TimeInterval,
        phase: CircadianPhase,
        soundscapeLabel: String
    ) {
        #if canImport(ActivityKit) && os(iOS)
        let state = FocusActivityAttributes.ContentState(
            isRunning: isRunning,
            endDate: Date().addingTimeInterval(remainingSeconds),
            remainingSeconds: remainingSeconds,
            totalSeconds: totalSeconds,
            phaseRawValue: phase.rawValue,
            soundscapeLabel: soundscapeLabel
        )
        let staleDate = isRunning ? Date().addingTimeInterval(remainingSeconds + 60) : nil
        Task.detached {
            let content = ActivityContent(state: state, staleDate: staleDate)
            for activity in Activity<FocusActivityAttributes>.activities {
                await activity.update(content)
            }
        }
        #endif
    }

    func end() {
        #if canImport(ActivityKit) && os(iOS)
        Task.detached {
            for activity in Activity<FocusActivityAttributes>.activities {
                let finalState = activity.content.state
                let content = ActivityContent(state: finalState, staleDate: nil)
                await activity.end(content, dismissalPolicy: .immediate)
            }
        }
        #endif
    }
}
