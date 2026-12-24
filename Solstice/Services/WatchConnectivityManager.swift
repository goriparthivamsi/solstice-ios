import Foundation
import Observation
#if canImport(WatchConnectivity)
import WatchConnectivity
#endif

/// iOS-side WatchConnectivity manager synchronizing timer state and commands with watchOS.
@Observable
@MainActor
final class WatchConnectivityManager: NSObject {
    var isPaired: Bool = false
    var isWatchAppInstalled: Bool = false
    var isReachable: Bool = false

    var onRemoteCommand: ((SyncPayload.Command) -> Void)?

    override init() {
        super.init()
        #if canImport(WatchConnectivity) && os(iOS)
        if WCSession.isSupported() {
            let session = WCSession.default
            session.delegate = self
            session.activate()
        }
        #endif
    }

    func send(payload: SyncPayload) {
        #if canImport(WatchConnectivity) && os(iOS)
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        guard session.activationState == .activated,
              session.isPaired,
              session.isWatchAppInstalled else { return }
        let dict = payload.toDictionary()
        guard !dict.isEmpty else { return }

        if session.isReachable {
            session.sendMessage(dict, replyHandler: nil, errorHandler: nil)
        }
        try? session.updateApplicationContext(dict)
        #endif
    }
}

#if canImport(WatchConnectivity) && os(iOS)
extension WatchConnectivityManager: WCSessionDelegate {
    nonisolated func session(
        _ session: WCSession,
        activationDidCompleteWith activationState: WCSessionActivationState,
        error: Error?
    ) {
        let paired = session.isPaired
        let installed = session.isWatchAppInstalled
        let reachable = session.isReachable
        Task { @MainActor [weak self] in
            self?.isPaired = paired
            self?.isWatchAppInstalled = installed
            self?.isReachable = reachable
        }
    }

    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {}

    nonisolated func sessionDidDeactivate(_ session: WCSession) {
        session.activate()
    }

    nonisolated func sessionReachabilityDidChange(_ session: WCSession) {
        let reachable = session.isReachable
        Task { @MainActor [weak self] in
            self?.isReachable = reachable
        }
    }

    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        guard let payload = SyncPayload.from(dictionary: message) else { return }
        Task { @MainActor [weak self] in
            self?.onRemoteCommand?(payload.command)
        }
    }
}
#endif
