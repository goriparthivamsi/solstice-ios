import Foundation
import SwiftUI

/// Represents the five circadian light windows driving Solstice's Liquid Glass palette.
enum CircadianPhase: String, CaseIterable, Codable, Identifiable, Sendable {
    case dawn
    case daylight
    case goldenHour
    case twilight
    case night

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .dawn: return "Dawn"
        case .daylight: return "Daylight"
        case .goldenHour: return "Golden Hour"
        case .twilight: return "Twilight"
        case .night: return "Night"
        }
    }

    var focusHeadline: String {
        switch self {
        case .dawn: return "Rising Focus"
        case .daylight: return "Peak Focus"
        case .goldenHour: return "Peak Focus"
        case .twilight: return "Evening Flow"
        case .night: return "Wind Down"
        }
    }

    var guidance: String {
        switch self {
        case .dawn: return "Gentle warm-up & planning"
        case .daylight: return "Peak cognitive clarity"
        case .goldenHour: return "Deep creative synthesis"
        case .twilight: return "Unwind & capture open loops"
        case .night: return "Low-stimulation restorative rest"
        }
    }

    var peakSubtitle: String {
        switch self {
        case .dawn: return "Morning Rise · 1.5h to peak"
        case .daylight: return "Circadian Peak · 2h remaining"
        case .goldenHour: return "Circadian Peak · 2h remaining"
        case .twilight: return "Creative Drift · 1h remaining"
        case .night: return "Restorative Window · Soft light"
        }
    }

    /// Baseline circadian readiness percentage for each light window.
    var baselineEnergyPercent: Int {
        switch self {
        case .dawn: return 74
        case .daylight: return 88
        case .goldenHour: return 84
        case .twilight: return 68
        case .night: return 46
        }
    }

    var symbolName: String {
        switch self {
        case .dawn: return "sunrise.fill"
        case .daylight: return "sun.max.fill"
        case .goldenHour: return "sun.haze.fill"
        case .twilight: return "sunset.fill"
        case .night: return "moon.stars.fill"
        }
    }

    /// Resolves the active circadian phase from the current wall-clock hour (0–23).
    static func current(for date: Date = .now, calendar: Calendar = .current) -> CircadianPhase {
        let hour = calendar.component(.hour, from: date)
        return phase(forHour: hour)
    }

    static func phase(forHour hour: Int) -> CircadianPhase {
        switch hour {
        case 5..<8: return .dawn
        case 8..<16: return .daylight
        case 16..<19: return .goldenHour
        case 19..<22: return .twilight
        default: return .night
        }
    }

    static func greeting(for date: Date = .now, calendar: Calendar = .current) -> String {
        let hour = calendar.component(.hour, from: date)
        switch hour {
        case 5..<12: return "Good morning"
        case 12..<17: return "Good afternoon"
        default: return "Good evening"
        }
    }

    /// Warm amber -> twilight indigo core colors per phase.
    var primaryColor: Color {
        switch self {
        case .dawn: return Color(red: 0.97, green: 0.72, blue: 0.42)       // #F7B86B
        case .daylight: return Color(red: 0.95, green: 0.62, blue: 0.29)   // #F29D4B
        case .goldenHour: return Color(red: 0.95, green: 0.62, blue: 0.29) // #F29D4B
        case .twilight: return Color(red: 0.61, green: 0.45, blue: 0.95)   // #9B72F2
        case .night: return Color(red: 0.36, green: 0.44, blue: 0.88)      // #5C70E0
        }
    }

    var secondaryColor: Color {
        switch self {
        case .dawn: return Color(red: 0.86, green: 0.48, blue: 0.50)
        case .daylight: return Color(red: 0.35, green: 0.24, blue: 0.56)
        case .goldenHour: return Color(red: 0.29, green: 0.18, blue: 0.44) // #4B2D6F
        case .twilight: return Color(red: 0.20, green: 0.14, blue: 0.38)
        case .night: return Color(red: 0.06, green: 0.08, blue: 0.19)
        }
    }

    var accentColor: Color {
        switch self {
        case .dawn: return Color(red: 0.98, green: 0.84, blue: 0.56)
        case .daylight: return Color(red: 0.97, green: 0.77, blue: 0.49)   // #F7C57C
        case .goldenHour: return Color(red: 0.97, green: 0.77, blue: 0.49) // #F7C57C
        case .twilight: return Color(red: 0.78, green: 0.58, blue: 0.99)
        case .night: return Color(red: 0.53, green: 0.84, blue: 1.00)      // #87D6FF
        }
    }
}
