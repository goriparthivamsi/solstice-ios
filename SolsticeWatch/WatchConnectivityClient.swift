import Foundation
import Observation
#if canImport(WatchConnectivity)
import WatchConnectivity
#endif
#if canImport(WatchKit)
import WatchKit
#endif

/// watchOS companion state client handling live bidirectional WatchConnectivity,
/// background ApplicationContext fallback, local countdown ticking, and Taptic Engine wrist haptics.
@Observable
@MainActor
final class WatchConnectivityClient: NSObject {
    var payload = SyncPayload()
    var isReachable: Bool = false

    private var localTickTask: Task<Void, Never>?
    private var breathCounter: Int = 0

    override init() {
        super.init()
        #if canImport(WatchConnectivity) && os(watchOS)
        if WCSession.isSupported() {
            let session = WCSession.default
            session.delegate = self
            session.activate()
        }
        #endif
    }

    var currentPhase: CircadianPhase {
        CircadianPhase(rawValue: payload.phaseRawValue) ?? CircadianPhase.current()
    }

    var formattedRemaining: String {
        let total = max(0, Int(payload.remainingSeconds.rounded(.up)))
        return String(format: "%02d:%02d", total / 60, total % 60)
    }

    func send(command: SyncPayload.Command) {
        // Trigger immediate tactile feedback on the wrist.
        switch command {
        case .start:
            playTaptic(.start)
            payload.isRunning = true
            startLocalTick()
        case .pause:
            playTaptic(.click)
            payload.isRunning = false
            stopLocalTick()
        case .end, .reset:
            playTaptic(.stop)
            payload.isRunning = false
            payload.remainingSeconds = payload.totalDurationSeconds
            stopLocalTick()
        case .requestSnapshot, .stateUpdate:
            break
        }

        #if canImport(WatchConnectivity) && os(watchOS)
        guard WCSession.isSupported() else { return }
        let msg = SyncPayload(command: command).toDictionary()
        guard !msg.isEmpty else { return }
        if WCSession.default.isReachable {
            WCSession.default.sendMessage(msg, replyHandler: nil, errorHandler: nil)
        } else {
            try? WCSession.default.updateApplicationContext(msg)
        }
        #endif
    }

    private func applyIncomingPayload(_ decoded: SyncPayload) {
        let wasRunning = payload.isRunning
        payload = decoded

        if decoded.isRunning && !wasRunning {
            playTaptic(.start)
            startLocalTick()
        } else if !decoded.isRunning && wasRunning {
            stopLocalTick()
            if decoded.remainingSeconds <= 1 {
                playTaptic(.success)
            } else {
                playTaptic(.click)
            }
        } else if decoded.isRunning {
            startLocalTick()
        }
    }

    private func startLocalTick() {
        localTickTask?.cancel()
        breathCounter = 0
        localTickTask = Task { [weak self] in
            while let self, !Task.isCancelled, self.payload.isRunning {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled, self.payload.isRunning else { break }
                if self.payload.remainingSeconds > 1 {
                    self.payload.remainingSeconds -= 1
                    self.breathCounter += 1
                    // Subtle Taptic breath transition pulse every 4 seconds.
                    if self.breathCounter.isMultiple(of: 4) {
                        self.playTaptic(.click)
                    }
                } else {
                    self.payload.remainingSeconds = 0
                    self.payload.isRunning = false
                    self.playTaptic(.success)
                }
            }
        }
    }

    private func stopLocalTick() {
        localTickTask?.cancel()
        localTickTask = nil
    }

    private enum TapticCue { case start, click, stop, success }

    private func playTaptic(_ cue: TapticCue) {
        #if canImport(WatchKit) && os(watchOS)
        let device = WKInterfaceDevice.current()
        switch cue {
        case .start: device.play(.start)
        case .click: device.play(.click)
        case .stop: device.play(.stop)
        case .success: device.play(.success)
        }
        #endif
    }
}

#if canImport(WatchConnectivity) && os(watchOS)
extension WatchConnectivityClient: WCSessionDelegate {
    nonisolated func session(
        _ session: WCSession,
        activationDidCompleteWith activationState: WCSessionActivationState,
        error: Error?
    ) {
        let reachable = session.isReachable
        Task { @MainActor [weak self] in
            self?.isReachable = reachable
            if reachable {
                self?.send(command: .requestSnapshot)
            }
        }
    }

    nonisolated func sessionReachabilityDidChange(_ session: WCSession) {
        let reachable = session.isReachable
        Task { @MainActor [weak self] in
            self?.isReachable = reachable
        }
    }

    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        guard let decoded = SyncPayload.from(dictionary: message) else { return }
        Task { @MainActor [weak self] in
            self?.applyIncomingPayload(decoded)
        }
    }

    nonisolated func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        guard let decoded = SyncPayload.from(dictionary: applicationContext) else { return }
        Task { @MainActor [weak self] in
            self?.applyIncomingPayload(decoded)
        }
    }
}
#endif
