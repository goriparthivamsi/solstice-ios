import Foundation
#if os(iOS)
import CoreHaptics
import UIKit
#endif

/// Core Haptics engine providing organic breathing pulse cues and session milestone feedback,
/// gracefully falling back to UIImpactFeedbackGenerator when Core Haptics is unavailable.
@MainActor
final class HapticsController {
    #if os(iOS)
    private var engine: CHHapticEngine?
    private let supportsHaptics: Bool
    #endif

    init() {
        #if os(iOS)
        self.supportsHaptics = CHHapticEngine.capabilitiesForHardware().supportsHaptics
        prepareEngineIfNeeded()
        #endif
    }

    func playBreathPulse(isInhale: Bool) {
        #if os(iOS)
        guard supportsHaptics else {
            UIImpactFeedbackGenerator(style: .soft).impactOccurred(intensity: isInhale ? 0.55 : 0.35)
            return
        }
        prepareEngineIfNeeded()
        guard let engine else { return }

        let intensityStart: Float = isInhale ? 0.15 : 0.42
        let intensityEnd: Float = isInhale ? 0.45 : 0.10
        let sharpness: Float = isInhale ? 0.28 : 0.18

        let event = CHHapticEvent(
            eventType: .hapticContinuous,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: intensityStart),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: sharpness)
            ],
            relativeTime: 0,
            duration: 0.55
        )
        let curve = CHHapticParameterCurve(
            parameterID: .hapticIntensityControl,
            controlPoints: [
                .init(relativeTime: 0.0, value: intensityStart),
                .init(relativeTime: 0.55, value: intensityEnd)
            ],
            relativeTime: 0
        )

        do {
            let pattern = try CHHapticPattern(events: [event], parameterCurves: [curve])
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: CHHapticTimeImmediate)
        } catch {
            UIImpactFeedbackGenerator(style: .soft).impactOccurred(intensity: 0.4)
        }
        #endif
    }

    func playSessionStart() {
        #if os(iOS)
        guard supportsHaptics else {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            return
        }
        playTransientPair(firstIntensity: 0.55, secondIntensity: 0.85, sharpness: 0.45, gap: 0.11)
        #endif
    }

    func playPause() {
        #if os(iOS)
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        #endif
    }

    func playSessionComplete() {
        #if os(iOS)
        guard supportsHaptics else {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            return
        }
        playTransientPair(firstIntensity: 0.70, secondIntensity: 1.0, sharpness: 0.65, gap: 0.14)
        #endif
    }

    #if os(iOS)
    private nonisolated static func makeResetHandler(
        for controller: HapticsController
    ) -> CHHapticEngine.ResetHandler {
        return { [weak controller] in
            Task { @MainActor in
                try? controller?.engine?.start()
            }
        }
    }

    private func prepareEngineIfNeeded() {
        guard supportsHaptics else { return }
        if engine == nil {
            engine = try? CHHapticEngine()
            engine?.resetHandler = Self.makeResetHandler(for: self)
        }
        try? engine?.start()
    }

    private func playTransientPair(
        firstIntensity: Float,
        secondIntensity: Float,
        sharpness: Float,
        gap: TimeInterval
    ) {
        prepareEngineIfNeeded()
        guard let engine else { return }
        let e1 = CHHapticEvent(
            eventType: .hapticTransient,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: firstIntensity),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: sharpness)
            ],
            relativeTime: 0
        )
        let e2 = CHHapticEvent(
            eventType: .hapticTransient,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: secondIntensity),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: min(1.0, sharpness + 0.15))
            ],
            relativeTime: gap
        )
        if let pattern = try? CHHapticPattern(events: [e1, e2], parameters: []),
           let player = try? engine.makePlayer(with: pattern) {
            try? player.start(atTime: CHHapticTimeImmediate)
        }
    }
    #endif
}
