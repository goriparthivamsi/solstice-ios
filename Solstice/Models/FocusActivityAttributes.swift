#if canImport(ActivityKit)
import ActivityKit
import Foundation

struct FocusActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable, Sendable {
        var isRunning: Bool
        var endDate: Date
        var remainingSeconds: TimeInterval
        var totalSeconds: TimeInterval
        var phaseRawValue: String
        var soundscapeLabel: String

        var progress: Double {
            guard totalSeconds > 0 else { return 0 }
            let elapsed = max(0, totalSeconds - remainingSeconds)
            return min(1.0, max(0.0, elapsed / totalSeconds))
        }
    }

    var sessionTitle: String
}
#endif
