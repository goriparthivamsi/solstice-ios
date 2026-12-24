import Foundation
import Observation
import SwiftData
#if canImport(WidgetKit)
import WidgetKit
#endif

/// Observable state machine coordinating the focus timer, circadian phase,
/// SwiftData persistence, App Group shared state, Core Haptics, Live Activity updates,
/// and WatchConnectivity sync.
@Observable
@MainActor
final class FocusTimerStore {
    struct Preset: Identifiable, Hashable, Sendable {
        let id: String
        let title: String
        let minutes: Int
        let subtitle: String
    }

    struct UpcomingBlock: Identifiable, Hashable, Sendable {
        let id: String
        let title: String
        let timeLabel: String
        let symbolName: String
        let minutes: Int
        let progressRatio: Double
    }

    static let presets: [Preset] = [
        Preset(id: "deep", title: "Deep Work", minutes: 45, subtitle: "Architecture & synthesis"),
        Preset(id: "rhythm", title: "Rhythm", minutes: 25, subtitle: "Classic circadian block"),
        Preset(id: "reset", title: "Wind Down", minutes: 15, subtitle: "Breath & eyes off-screen")
    ]

    static let defaultUpcoming: [UpcomingBlock] = [
        UpcomingBlock(
            id: "system-design",
            title: "System Design",
            timeLabel: "7:30 PM",
            symbolName: "calendar",
            minutes: 45,
            progressRatio: 0.56
        ),
        UpcomingBlock(
            id: "wind-down",
            title: "Wind Down",
            timeLabel: "9:45 PM",
            symbolName: "moon.fill",
            minutes: 15,
            progressRatio: 0.14
        )
    ]

    var selectedPreset: Preset = FocusTimerStore.presets[0]
    var activePhase: CircadianPhase = CircadianPhase.current()
    var autoCircadianPhase: Bool = true
    var hapticsEnabled: Bool = true

    var totalDurationSeconds: TimeInterval = 45 * 60
    var remainingSeconds: TimeInterval = 24 * 60 + 18
    var isRunning: Bool = false
    var completedMinutesToday: Int = 65
    var sessionIndex: Int = 2
    var sessionTotal: Int = 4
    var activeSoundscapeLabel: String = "Soft Rain"
    var upcomingBlocks: [UpcomingBlock] = FocusTimerStore.defaultUpcoming

    /// Presentation state allowing Home Dashboard to transition seamlessly into Active Focus.
    var isPresentingFocusSession: Bool = false

    let watchManager = WatchConnectivityManager()
    private let liveActivity = LiveActivityController()
    private let haptics = HapticsController()
    private var tickTask: Task<Void, Never>?
    private var breathTickCounter: Int = 0
    private var sessionStartDate: Date?
    private var lastModelContext: ModelContext?

    init() {
        watchManager.onRemoteCommand = { [weak self] command in
            guard let self else { return }
            switch command {
            case .start:
                self.start(modelContext: self.lastModelContext)
            case .pause:
                self.pause()
            case .reset:
                self.reset()
            case .end:
                self.endSession(modelContext: self.lastModelContext)
            case .requestSnapshot:
                self.pushWatchSnapshot()
            case .stateUpdate:
                break
            }
        }
        registerDarwinObserver()
        let args = ProcessInfo.processInfo.arguments
        if let phaseIdx = args.firstIndex(of: "--phase"), args.indices.contains(phaseIdx + 1),
           let overridePhase = CircadianPhase(rawValue: args[phaseIdx + 1]) {
            autoCircadianPhase = false
            activePhase = overridePhase
        }
        syncSharedState()
    }

    var progress: Double {
        guard totalDurationSeconds > 0 else { return 0 }
        let elapsed = max(0, totalDurationSeconds - remainingSeconds)
        return min(1.0, max(0.0, elapsed / totalDurationSeconds))
    }

    var circadianEnergyPercent: Int {
        let base = activePhase.baselineEnergyPercent
        let bonus = min(8, completedMinutesToday / 25)
        return min(98, max(35, base + (isRunning ? 2 : 0) + (bonus > 2 ? 0 : 0)))
    }

    var formattedRemaining: String {
        let total = max(0, Int(remainingSeconds.rounded(.up)))
        let minutes = total / 60
        let seconds = total % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    var sessionProgressLabel: String {
        "\(selectedPreset.title) · Session \(sessionIndex) of \(sessionTotal)"
    }

    func selectPreset(_ preset: Preset) {
        if isRunning { pause() }
        selectedPreset = preset
        totalDurationSeconds = TimeInterval(preset.minutes * 60)
        remainingSeconds = totalDurationSeconds
        syncSharedState()
        pushWatchSnapshot()
    }

    func launchQuickSession(title: String, minutes: Int, modelContext: ModelContext?) {
        let matched = Self.presets.first(where: { $0.title == title })
            ?? Preset(id: title.lowercased(), title: title, minutes: minutes, subtitle: "Scheduled focus block")
        selectedPreset = matched
        totalDurationSeconds = TimeInterval(minutes * 60)
        if !isRunning {
            remainingSeconds = totalDurationSeconds
        }
        isPresentingFocusSession = true
        start(modelContext: modelContext)
    }

    func setManualPhase(_ phase: CircadianPhase) {
        autoCircadianPhase = false
        activePhase = phase
        syncSharedState()
        pushWatchSnapshot()
    }

    func enableAutoPhase() {
        autoCircadianPhase = true
        activePhase = CircadianPhase.current()
        syncSharedState()
        pushWatchSnapshot()
    }

    func toggle(modelContext: ModelContext?) {
        lastModelContext = modelContext
        if isRunning {
            pause()
        } else {
            start(modelContext: modelContext)
        }
    }

    func start(modelContext: ModelContext?) {
        lastModelContext = modelContext
        guard !isRunning else { return }
        if remainingSeconds <= 0 {
            remainingSeconds = totalDurationSeconds
        }
        isRunning = true
        breathTickCounter = 0
        sessionStartDate = Date.now
        if autoCircadianPhase {
            activePhase = CircadianPhase.current()
        }
        if hapticsEnabled {
            haptics.playSessionStart()
        }

        liveActivity.start(
            sessionTitle: selectedPreset.title,
            remainingSeconds: remainingSeconds,
            totalSeconds: totalDurationSeconds,
            phase: activePhase,
            soundscapeLabel: activeSoundscapeLabel
        )
        syncSharedState()
        pushWatchSnapshot()

        tickTask?.cancel()
        tickTask = Task { [weak self] in
            while let self, !Task.isCancelled, self.isRunning {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled, self.isRunning else { break }
                if self.remainingSeconds > 1 {
                    self.remainingSeconds -= 1
                    self.breathTickCounter += 1
                    // Subtle Core Haptics breath transition every 4s (inhale/exhale cadence).
                    if self.hapticsEnabled && self.breathTickCounter.isMultiple(of: 4) {
                        let isInhale = (self.breathTickCounter / 4).isMultiple(of: 2)
                        self.haptics.playBreathPulse(isInhale: isInhale)
                    }
                } else {
                    self.remainingSeconds = 0
                    self.completeSession()
                }
            }
        }
    }

    func pause() {
        guard isRunning else { return }
        isRunning = false
        tickTask?.cancel()
        tickTask = nil
        if hapticsEnabled {
            haptics.playPause()
        }
        liveActivity.update(
            isRunning: false,
            remainingSeconds: remainingSeconds,
            totalSeconds: totalDurationSeconds,
            phase: activePhase,
            soundscapeLabel: activeSoundscapeLabel
        )
        syncSharedState()
        pushWatchSnapshot()
    }

    func endSession(modelContext: ModelContext?) {
        lastModelContext = modelContext
        let elapsed = max(0, totalDurationSeconds - remainingSeconds)
        isRunning = false
        tickTask?.cancel()
        tickTask = nil

        if elapsed >= 60 {
            let partial = FocusSession(
                title: selectedPreset.title,
                startedAt: sessionStartDate ?? Date.now.addingTimeInterval(-elapsed),
                endedAt: Date.now,
                plannedDurationSeconds: totalDurationSeconds,
                completedDurationSeconds: elapsed,
                phase: activePhase,
                dominantSoundscapeRawValue: activeSoundscapeLabel,
                isCompleted: true
            )
            lastModelContext?.insert(partial)
            try? lastModelContext?.save()
            completedMinutesToday += Int((elapsed / 60.0).rounded())
        }

        remainingSeconds = totalDurationSeconds
        sessionStartDate = nil
        isPresentingFocusSession = false
        liveActivity.end()
        syncSharedState()
        pushWatchSnapshot()
    }

    func reset() {
        isRunning = false
        tickTask?.cancel()
        tickTask = nil
        remainingSeconds = totalDurationSeconds
        sessionStartDate = nil
        liveActivity.end()
        syncSharedState()
        pushWatchSnapshot()
    }

    func reconcileExternalLiveActivityAction() {
        guard let action = SharedTimerStore.consumePendingAction() else { return }
        switch action {
        case .togglePause:
            toggle(modelContext: lastModelContext)
        case .end:
            endSession(modelContext: lastModelContext)
        }
    }

    private func completeSession() {
        isRunning = false
        tickTask?.cancel()
        tickTask = nil
        if hapticsEnabled {
            haptics.playSessionComplete()
        }

        let finished = FocusSession(
            title: selectedPreset.title,
            startedAt: sessionStartDate ?? Date.now.addingTimeInterval(-totalDurationSeconds),
            endedAt: Date.now,
            plannedDurationSeconds: totalDurationSeconds,
            completedDurationSeconds: totalDurationSeconds,
            phase: activePhase,
            dominantSoundscapeRawValue: activeSoundscapeLabel,
            isCompleted: true
        )
        lastModelContext?.insert(finished)
        try? lastModelContext?.save()

        completedMinutesToday += Int((totalDurationSeconds / 60.0).rounded())
        sessionIndex = min(sessionTotal, sessionIndex + 1)
        remainingSeconds = totalDurationSeconds
        liveActivity.end()
        syncSharedState()
        pushWatchSnapshot()
    }

    func syncSharedState() {
        let snapshot = SharedTimerSnapshot(
            isRunning: isRunning,
            endDate: Date().addingTimeInterval(remainingSeconds),
            remainingSeconds: remainingSeconds,
            totalDurationSeconds: totalDurationSeconds,
            phaseRawValue: activePhase.rawValue,
            sessionTitle: selectedPreset.title,
            dominantSoundscape: activeSoundscapeLabel,
            completedMinutesToday: completedMinutesToday,
            energyPercent: circadianEnergyPercent,
            sessionIndex: sessionIndex,
            sessionTotal: sessionTotal,
            updatedAt: .now
        )
        SharedTimerStore.save(snapshot)
        #if canImport(WidgetKit)
        WidgetCenter.shared.reloadAllTimelines()
        #endif
    }

    func pushWatchSnapshot() {
        let payload = SyncPayload(
            command: .stateUpdate,
            isRunning: isRunning,
            sessionTitle: selectedPreset.title,
            phaseRawValue: activePhase.rawValue,
            totalDurationSeconds: totalDurationSeconds,
            remainingSeconds: remainingSeconds,
            completedMinutesToday: completedMinutesToday,
            energyPercent: circadianEnergyPercent,
            sessionIndex: sessionIndex,
            sessionTotal: sessionTotal,
            timestamp: .now
        )
        watchManager.send(payload: payload)
    }

    private func registerDarwinObserver() {
        let center = CFNotificationCenterGetDarwinNotifyCenter()
        let observer = Unmanaged.passUnretained(self).toOpaque()
        CFNotificationCenterAddObserver(
            center,
            observer,
            { _, observerPointer, _, _, _ in
                guard let observerPointer else { return }
                let store = Unmanaged<FocusTimerStore>.fromOpaque(observerPointer).takeUnretainedValue()
                Task { @MainActor in
                    store.reconcileExternalLiveActivityAction()
                }
            },
            SolsticeSharedConstants.darwinActionNotification as CFString,
            nil,
            .deliverImmediately
        )
    }
}
