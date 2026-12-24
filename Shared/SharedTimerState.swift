import Foundation

/// App Group UserDefaults bridge sharing live timer state between
/// the Solstice iOS app, Home Screen widgets, Live Activities, StandBy, and App Intents.
public enum SolsticeSharedConstants {
    public static let appGroupID = "group.com.vamsigoriparthi.solstice"
    public static let darwinActionNotification = "com.vamsigoriparthi.solstice.liveActivityAction"
}

public struct SharedTimerSnapshot: Codable, Sendable, Equatable {
    public var isRunning: Bool
    public var endDate: Date
    public var remainingSeconds: TimeInterval
    public var totalDurationSeconds: TimeInterval
    public var phaseRawValue: String
    public var sessionTitle: String
    public var dominantSoundscape: String
    public var completedMinutesToday: Int
    public var energyPercent: Int
    public var sessionIndex: Int
    public var sessionTotal: Int
    public var updatedAt: Date

    public init(
        isRunning: Bool = false,
        endDate: Date = .now,
        remainingSeconds: TimeInterval = 45 * 60,
        totalDurationSeconds: TimeInterval = 45 * 60,
        phaseRawValue: String = "goldenHour",
        sessionTitle: String = "Deep Work",
        dominantSoundscape: String = "Soft Rain",
        completedMinutesToday: Int = 0,
        energyPercent: Int = 84,
        sessionIndex: Int = 2,
        sessionTotal: Int = 4,
        updatedAt: Date = .now
    ) {
        self.isRunning = isRunning
        self.endDate = endDate
        self.remainingSeconds = remainingSeconds
        self.totalDurationSeconds = totalDurationSeconds
        self.phaseRawValue = phaseRawValue
        self.sessionTitle = sessionTitle
        self.dominantSoundscape = dominantSoundscape
        self.completedMinutesToday = completedMinutesToday
        self.energyPercent = energyPercent
        self.sessionIndex = sessionIndex
        self.sessionTotal = sessionTotal
        self.updatedAt = updatedAt
    }

    public var progress: Double {
        guard totalDurationSeconds > 0 else { return 0 }
        let liveRemaining = effectiveRemainingSeconds(at: .now)
        let elapsed = max(0, totalDurationSeconds - liveRemaining)
        return min(1.0, max(0.0, elapsed / totalDurationSeconds))
    }

    public func effectiveRemainingSeconds(at date: Date = .now) -> TimeInterval {
        if isRunning {
            return max(0, endDate.timeIntervalSince(date))
        }
        return max(0, remainingSeconds)
    }
}

public enum SharedPendingAction: String, Codable, Sendable {
    case togglePause
    case end
}

public enum SharedTimerStore {
    private static let snapshotKey = "solstice.shared.timerSnapshot.v1"
    private static let pendingActionKey = "solstice.shared.pendingAction.v1"

    private static var defaults: UserDefaults {
        UserDefaults(suiteName: SolsticeSharedConstants.appGroupID) ?? .standard
    }

    public static func save(_ snapshot: SharedTimerSnapshot) {
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        defaults.set(data, forKey: snapshotKey)
    }

    public static func load() -> SharedTimerSnapshot {
        guard let data = defaults.data(forKey: snapshotKey),
              let snapshot = try? JSONDecoder().decode(SharedTimerSnapshot.self, from: data) else {
            return SharedTimerSnapshot()
        }
        return snapshot
    }

    public static func setPendingAction(_ action: SharedPendingAction?) {
        if let action {
            defaults.set(action.rawValue, forKey: pendingActionKey)
        } else {
            defaults.removeObject(forKey: pendingActionKey)
        }
    }

    public static func consumePendingAction() -> SharedPendingAction? {
        guard let raw = defaults.string(forKey: pendingActionKey),
              let action = SharedPendingAction(rawValue: raw) else {
            return nil
        }
        defaults.removeObject(forKey: pendingActionKey)
        return action
    }

    public static func postDarwinActionNotification() {
        let name = CFNotificationName(SolsticeSharedConstants.darwinActionNotification as CFString)
        CFNotificationCenterPostNotification(
            CFNotificationCenterGetDarwinNotifyCenter(),
            name,
            nil,
            nil,
            true
        )
    }
}
