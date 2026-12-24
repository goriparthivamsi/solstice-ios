import Foundation
import SwiftData

/// Local-first SwiftData model configured for CloudKit synchronization.
/// CloudKit rules: no `@Attribute(.unique)`, all non-optional properties carry defaults.
@Model
final class FocusSession {
    var id: UUID = UUID()
    var title: String = "Deep Focus"
    var startedAt: Date = Date.now
    var endedAt: Date?
    var plannedDurationSeconds: TimeInterval = 25 * 60
    var completedDurationSeconds: TimeInterval = 0
    var phaseRawValue: String = CircadianPhase.goldenHour.rawValue
    var dominantSoundscapeRawValue: String = "softRain"
    var isCompleted: Bool = false
    var notes: String = ""

    init(
        id: UUID = UUID(),
        title: String = "Deep Focus",
        startedAt: Date = .now,
        endedAt: Date? = nil,
        plannedDurationSeconds: TimeInterval = 25 * 60,
        completedDurationSeconds: TimeInterval = 0,
        phase: CircadianPhase = .goldenHour,
        dominantSoundscapeRawValue: String = "softRain",
        isCompleted: Bool = false,
        notes: String = ""
    ) {
        self.id = id
        self.title = title
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.plannedDurationSeconds = plannedDurationSeconds
        self.completedDurationSeconds = completedDurationSeconds
        self.phaseRawValue = phase.rawValue
        self.dominantSoundscapeRawValue = dominantSoundscapeRawValue
        self.isCompleted = isCompleted
        self.notes = notes
    }

    var phase: CircadianPhase {
        CircadianPhase(rawValue: phaseRawValue) ?? .goldenHour
    }

    var completedMinutes: Int {
        Int((completedDurationSeconds / 60.0).rounded())
    }
}
