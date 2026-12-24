import Foundation
import SwiftUI

enum SoundscapeKind: String, CaseIterable, Identifiable, Codable, Sendable {
    case softRain
    case warmVinyl
    case alpineWind

    var id: String { rawValue }

    var title: String {
        switch self {
        case .softRain: return "Soft Rain"
        case .warmVinyl: return "Warm Vinyl"
        case .alpineWind: return "Alpine Wind"
        }
    }

    var subtitle: String {
        switch self {
        case .softRain: return "Pink-filtered gentle downpour"
        case .warmVinyl: return "Analog crackle & soft harmonic hum"
        case .alpineWind: return "Slow resonant ridge breeze"
        }
    }

    var symbolName: String {
        switch self {
        case .softRain: return "cloud.rain.fill"
        case .warmVinyl: return "opticaldisc.fill"
        case .alpineWind: return "wind"
        }
    }

    /// Slider fill gradient colors aligned with Screen 2 (Active Focus).
    var sliderStartColor: Color {
        switch self {
        case .softRain: return Color(red: 0.25, green: 0.72, blue: 0.84)
        case .warmVinyl: return Color(red: 0.82, green: 0.67, blue: 0.47)
        case .alpineWind: return Color(red: 0.48, green: 0.56, blue: 0.64)
        }
    }

    var sliderEndColor: Color {
        switch self {
        case .softRain: return Color(red: 0.36, green: 0.88, blue: 0.90)   // #5CE1E6
        case .warmVinyl: return Color(red: 0.97, green: 0.85, blue: 0.64)  // warm cream/amber
        case .alpineWind: return Color(red: 0.62, green: 0.70, blue: 0.77) // muted slate
        }
    }

    var percentageColor: Color {
        switch self {
        case .softRain: return Color(red: 0.53, green: 0.92, blue: 0.95)
        case .warmVinyl: return Color(red: 0.96, green: 0.84, blue: 0.64)
        case .alpineWind: return Color.white.opacity(0.68)
        }
    }

    /// Default spatial position around the listener (meters, y = up, -z = forward).
    var defaultAzimuthDegrees: Float {
        switch self {
        case .softRain: return -35
        case .warmVinyl: return 0
        case .alpineWind: return 38
        }
    }
}

struct SoundscapeChannelState: Identifiable, Sendable, Equatable {
    let kind: SoundscapeKind
    var volume: Float
    var azimuthDegrees: Float
    var isMuted: Bool

    var id: String { kind.rawValue }

    /// Defaults match Screen 2 design reference: Soft Rain 80%, Warm Vinyl 50%, Alpine Wind 15%.
    static let defaults: [SoundscapeChannelState] = [
        SoundscapeChannelState(kind: .softRain, volume: 0.80, azimuthDegrees: -35, isMuted: false),
        SoundscapeChannelState(kind: .warmVinyl, volume: 0.50, azimuthDegrees: 0, isMuted: false),
        SoundscapeChannelState(kind: .alpineWind, volume: 0.15, azimuthDegrees: 38, isMuted: false)
    ]
}
