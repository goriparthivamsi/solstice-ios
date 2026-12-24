import Foundation

/// Shared Codable contract exchanged between iOS and watchOS via WatchConnectivity.
public struct SyncPayload: Codable, Sendable, Equatable {
    public enum Command: String, Codable, Sendable {
        case stateUpdate
        case start
        case pause
        case reset
        case end
        case requestSnapshot
    }

    public var command: Command
    public var isRunning: Bool
    public var sessionTitle: String
    public var phaseRawValue: String
    public var totalDurationSeconds: TimeInterval
    public var remainingSeconds: TimeInterval
    public var completedMinutesToday: Int
    public var energyPercent: Int
    public var sessionIndex: Int
    public var sessionTotal: Int
    public var timestamp: Date

    public init(
        command: Command = .stateUpdate,
        isRunning: Bool = false,
        sessionTitle: String = "Deep Work",
        phaseRawValue: String = "goldenHour",
        totalDurationSeconds: TimeInterval = 45 * 60,
        remainingSeconds: TimeInterval = 45 * 60,
        completedMinutesToday: Int = 0,
        energyPercent: Int = 84,
        sessionIndex: Int = 2,
        sessionTotal: Int = 4,
        timestamp: Date = .now
    ) {
        self.command = command
        self.isRunning = isRunning
        self.sessionTitle = sessionTitle
        self.phaseRawValue = phaseRawValue
        self.totalDurationSeconds = totalDurationSeconds
        self.remainingSeconds = remainingSeconds
        self.completedMinutesToday = completedMinutesToday
        self.energyPercent = energyPercent
        self.sessionIndex = sessionIndex
        self.sessionTotal = sessionTotal
        self.timestamp = timestamp
    }

    public var progress: Double {
        guard totalDurationSeconds > 0 else { return 0 }
        let elapsed = max(0, totalDurationSeconds - remainingSeconds)
        return min(1.0, max(0.0, elapsed / totalDurationSeconds))
    }

    public func toDictionary() -> [String: Any] {
        guard let data = try? JSONEncoder().encode(self),
              let dict = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return [:]
        }
        return dict
    }

    public static func from(dictionary: [String: Any]) -> SyncPayload? {
        guard JSONSerialization.isValidJSONObject(dictionary),
              let data = try? JSONSerialization.data(withJSONObject: dictionary) else {
            return nil
        }
        return try? JSONDecoder().decode(SyncPayload.self, from: data)
    }
}
