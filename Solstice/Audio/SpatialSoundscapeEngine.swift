@preconcurrency import AVFoundation
import Foundation
import Observation

/// Procedural spatial soundscape mixer built on AVAudioEngine + AVAudioEnvironmentNode.
/// Synthesizes Soft Rain, Warm Vinyl, and Alpine Wind in real time so audio plays
/// out of the box without bundled large MP3 assets.
@Observable
@MainActor
final class SpatialSoundscapeEngine {
    var channels: [SoundscapeChannelState] = SoundscapeChannelState.defaults
    var masterVolume: Float = 0.78 {
        didSet { updateOutputVolumes() }
    }
    var isPlaying: Bool = false

    private let engine = AVAudioEngine()
    private let environment = AVAudioEnvironmentNode()
    private var sourceNodes: [SoundscapeKind: AVAudioSourceNode] = [:]
    private var isConfigured = false

    init() {}

    func togglePlayback() {
        if isPlaying {
            stop()
        } else {
            start()
        }
    }

    func start() {
        configureIfNeeded()
        do {
            try configureAudioSession()
            if !engine.isRunning {
                try engine.start()
            }
            isPlaying = true
            updateOutputVolumes()
        } catch {
            isPlaying = false
        }
    }

    func stop() {
        if isConfigured && engine.isRunning {
            engine.pause()
        }
        isPlaying = false
    }

    func setVolume(_ volume: Float, for kind: SoundscapeKind) {
        guard let idx = channels.firstIndex(where: { $0.kind == kind }) else { return }
        channels[idx].volume = min(1.0, max(0.0, volume))
        updateOutputVolumes()
    }

    func setAzimuth(_ degrees: Float, for kind: SoundscapeKind) {
        guard let idx = channels.firstIndex(where: { $0.kind == kind }) else { return }
        channels[idx].azimuthDegrees = min(90, max(-90, degrees))
        updateSpatialPosition(for: channels[idx])
    }

    func toggleMute(for kind: SoundscapeKind) {
        guard let idx = channels.firstIndex(where: { $0.kind == kind }) else { return }
        channels[idx].isMuted.toggle()
        updateOutputVolumes()
    }

    var dominantTrackLabel: String {
        let active = channels.filter { !$0.isMuted }.max(by: { $0.volume < $1.volume })
        return active?.kind.title ?? "Silent"
    }

    private func configureAudioSession() throws {
        #if os(iOS)
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
        try session.setActive(true)
        #endif
    }

    private func configureIfNeeded() {
        guard !isConfigured else { return }
        isConfigured = true

        engine.attach(environment)
        engine.connect(environment, to: engine.mainMixerNode, format: nil)
        environment.listenerPosition = AVAudio3DPoint(x: 0, y: 0, z: 0)
        environment.renderingAlgorithm = .HRTFHQ

        let format = AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 1)!

        for kind in SoundscapeKind.allCases {
            let node = ProceduralDSPState.makeSourceNode(for: kind, format: format)
            sourceNodes[kind] = node
            engine.attach(node)
            engine.connect(node, to: environment, format: format)
            if let state = channels.first(where: { $0.kind == kind }) {
                updateSpatialPosition(for: state)
            }
        }
        updateOutputVolumes()
    }

    private func updateOutputVolumes() {
        for state in channels {
            guard let node = sourceNodes[state.kind] else { continue }
            node.volume = state.isMuted ? 0.0 : (state.volume * masterVolume)
        }
    }

    private func updateSpatialPosition(for state: SoundscapeChannelState) {
        guard let node = sourceNodes[state.kind] else { return }
        let radians = state.azimuthDegrees * (.pi / 180.0)
        let radius: Float = 2.4
        node.position = AVAudio3DPoint(
            x: sin(radians) * radius,
            y: state.kind == .softRain ? 0.8 : 0.0,
            z: -cos(radians) * radius
        )
    }
}

/// Real-time safe DSP sample generator for ambient textures.
/// Intentionally non-isolated so CoreAudio's real-time render thread never triggers
/// Swift 6 MainActor executor assertions.
private final class ProceduralDSPState: @unchecked Sendable {
    nonisolated static func makeSourceNode(for kind: SoundscapeKind, format: AVAudioFormat) -> AVAudioSourceNode {
        let state = ProceduralDSPState(kind: kind, sampleRate: format.sampleRate)
        return AVAudioSourceNode(format: format) { _, _, frameCount, audioBufferList -> OSStatus in
            let ablPointer = UnsafeMutableAudioBufferListPointer(audioBufferList)
            for frame in 0..<Int(frameCount) {
                let sample = state.nextSample()
                for buffer in ablPointer {
                    if let data = buffer.mData?.assumingMemoryBound(to: Float.self) {
                        data[frame] = sample
                    }
                }
            }
            return noErr
        }
    }
    private let kind: SoundscapeKind
    private let sampleRate: Double
    private var b0: Float = 0
    private var b1: Float = 0
    private var b2: Float = 0
    private var lpState: Float = 0
    private var phase: Double = 0
    private var lfoPhase: Double = 0
    private var seed: UInt64 = 0x9E37_79B9_7F4A_7C15

    init(kind: SoundscapeKind, sampleRate: Double) {
        self.kind = kind
        self.sampleRate = sampleRate
    }

    private func nextWhite() -> Float {
        // Fast xorshift64* PRNG suitable for audio render thread.
        seed ^= seed >> 12
        seed ^= seed << 25
        seed ^= seed >> 27
        let val = seed &* 0x2545_F491_4F6C_DD1D
        let norm = Float(val & 0x00FF_FFFF) / Float(0x00FF_FFFF)
        return norm * 2.0 - 1.0
    }

    func nextSample() -> Float {
        let white = nextWhite()
        switch kind {
        case .softRain:
            // Paul Kellet pink-noise approximation for warm rainfall texture.
            b0 = 0.99765 * b0 + white * 0.0990460
            b1 = 0.96300 * b1 + white * 0.2965164
            b2 = 0.57000 * b2 + white * 1.0526913
            let pink = (b0 + b1 + b2 + white * 0.1848) * 0.055
            return pink

        case .warmVinyl:
            // Gentle low-frequency turntable warmth + sparse micro-crackles.
            phase += 2.0 * .pi * 58.0 / sampleRate
            if phase > 2.0 * .pi { phase -= 2.0 * .pi }
            let hum = Float(sin(phase)) * 0.025
            let hiss = lpState * 0.92 + white * 0.08
            lpState = hiss
            let pop: Float = abs(white) > 0.9965 ? white * 0.28 : 0.0
            return (hiss * 0.06) + hum + pop

        case .alpineWind:
            // Slow LFO-modulated low-pass sweep evoking ridge wind.
            lfoPhase += 2.0 * .pi * 0.11 / sampleRate
            if lfoPhase > 2.0 * .pi { lfoPhase -= 2.0 * .pi }
            let cutoffCoeff = 0.025 + 0.045 * Float(0.5 + 0.5 * sin(lfoPhase))
            lpState += cutoffCoeff * (white - lpState)
            return lpState * 0.22
        }
    }
}
