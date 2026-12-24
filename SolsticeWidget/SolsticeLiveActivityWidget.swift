#if canImport(ActivityKit) && canImport(WidgetKit)
import ActivityKit
import AppIntents
import SwiftUI
import WidgetKit

struct SolsticeLiveActivityWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: FocusActivityAttributes.self) { context in
            LockScreenAndStandByView(context: context)
        } dynamicIsland: { context in
            let phase = CircadianPhase(rawValue: context.state.phaseRawValue) ?? .goldenHour
            let amberColor = Color(red: 247 / 255, green: 197 / 255, blue: 124 / 255)
            let cyanColor = Color(red: 92 / 255, green: 225 / 255, blue: 230 / 255)
            let coralColor = Color(red: 240 / 255, green: 112 / 255, blue: 108 / 255)

            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    HStack(spacing: 7) {
                        Image(systemName: phase.symbolName)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(phase.accentColor)
                        VStack(alignment: .leading, spacing: 1) {
                            Text(context.attributes.sessionTitle)
                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                                .foregroundStyle(.white)
                                .lineLimit(1)
                            Text(phase.displayName)
                                .font(.system(size: 11, weight: .medium, design: .rounded))
                                .foregroundStyle(Color.white.opacity(0.68))
                        }
                    }
                    .padding(.leading, 4)
                }

                DynamicIslandExpandedRegion(.trailing) {
                    if context.state.isRunning {
                        Text(timerInterval: Date.now...max(Date.now, context.state.endDate), countsDown: true)
                            .font(.system(size: 20, weight: .semibold, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(amberColor)
                            .frame(width: 72, alignment: .trailing)
                            .padding(.trailing, 4)
                    } else {
                        Text(formattedSeconds(context.state.remainingSeconds))
                            .font(.system(size: 18, weight: .semibold, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(Color.white.opacity(0.75))
                            .padding(.trailing, 4)
                    }
                }

                DynamicIslandExpandedRegion(.bottom) {
                    VStack(spacing: 10) {
                        // Glowing circadian progress bar
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule()
                                    .fill(Color.white.opacity(0.14))
                                Capsule()
                                    .fill(
                                        LinearGradient(
                                            colors: [amberColor, phase.primaryColor, cyanColor],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .frame(width: max(12, geo.size.width * context.state.progress))
                            }
                        }
                        .frame(height: 6)

                        // Interactive App Intent controls (Pause/Resume & End)
                        HStack(spacing: 10) {
                            HStack(spacing: 5) {
                                MiniWaveformGlyph(color: cyanColor, isAnimating: context.state.isRunning)
                                Text(context.state.soundscapeLabel)
                                    .font(.system(size: 11.5, weight: .medium, design: .rounded))
                                    .foregroundStyle(Color.white.opacity(0.75))
                                    .lineLimit(1)
                            }

                            Spacer()

                            Button(intent: TogglePauseFocusIntent()) {
                                Label(
                                    context.state.isRunning ? "Pause" : "Resume",
                                    systemImage: context.state.isRunning ? "pause.fill" : "play.fill"
                                )
                                .font(.system(size: 12, weight: .semibold, design: .rounded))
                                .foregroundStyle(cyanColor)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(
                                    Capsule()
                                        .fill(cyanColor.opacity(0.18))
                                        .overlay {
                                            Capsule().strokeBorder(cyanColor.opacity(0.55), lineWidth: 0.8)
                                        }
                                )
                            }
                            .buttonStyle(.plain)

                            Button(intent: EndFocusSessionIntent()) {
                                Label("End", systemImage: "stop.fill")
                                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                                    .foregroundStyle(coralColor)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(
                                        Capsule()
                                            .fill(coralColor.opacity(0.18))
                                            .overlay {
                                                Capsule().strokeBorder(coralColor.opacity(0.55), lineWidth: 0.8)
                                            }
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 4)
                    .padding(.top, 4)
                }
            } compactLeading: {
                HStack(spacing: 4) {
                    Circle()
                        .fill(context.state.isRunning ? cyanColor : amberColor)
                        .frame(width: 6, height: 6)
                    MiniWaveformGlyph(
                        color: context.state.isRunning ? amberColor : Color.white.opacity(0.65),
                        isAnimating: context.state.isRunning
                    )
                }
                .padding(.leading, 2)
            } compactTrailing: {
                if context.state.isRunning {
                    Text(timerInterval: Date.now...max(Date.now, context.state.endDate), countsDown: true)
                        .font(.system(size: 12.5, weight: .semibold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(amberColor)
                        .frame(width: 46, alignment: .trailing)
                } else {
                    Text("Paused")
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color.white.opacity(0.8))
                }
            } minimal: {
                ZStack {
                    Circle()
                        .stroke(phase.accentColor.opacity(0.45), lineWidth: 1.5)
                    Image(systemName: phase.symbolName)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(phase.accentColor)
                }
            }
            .widgetURL(URL(string: "solstice://focus"))
            .keylineTint(amberColor)
        }
    }

    private func formattedSeconds(_ seconds: TimeInterval) -> String {
        let total = max(0, Int(seconds.rounded(.up)))
        return String(format: "%02d:%02d", total / 60, total % 60)
    }
}

/// Lock Screen Liquid Glass card + high-contrast StandBy bedside/desk presentation.
private struct LockScreenAndStandByView: View {
    let context: ActivityViewContext<FocusActivityAttributes>
    @Environment(\.isLuminanceReduced) private var isLuminanceReduced

    var body: some View {
        let phase = CircadianPhase(rawValue: context.state.phaseRawValue) ?? .goldenHour
        let amber = Color(red: 247 / 255, green: 197 / 255, blue: 124 / 255)
        let cyan = Color(red: 92 / 255, green: 225 / 255, blue: 230 / 255)

        HStack(spacing: 14) {
            // Mini circadian ring progress emblem
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.16), lineWidth: 4)
                Circle()
                    .trim(from: 0, to: max(0.08, context.state.progress))
                    .stroke(
                        AngularGradient(
                            colors: [amber, phase.primaryColor, cyan, amber],
                            center: .center
                        ),
                        style: StrokeStyle(lineWidth: 4, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))

                Image(systemName: phase.symbolName)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(amber)
            }
            .frame(width: 42, height: 42)

            VStack(alignment: .leading, spacing: 3) {
                Text(context.attributes.sessionTitle)
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                Text("\(phase.displayName) · \(context.state.soundscapeLabel)")
                    .font(.system(size: 12.5, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.75))
                    .lineLimit(1)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 6) {
                if context.state.isRunning {
                    Text(timerInterval: Date.now...max(Date.now, context.state.endDate), countsDown: true)
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(isLuminanceReduced ? amber.opacity(0.85) : .white)
                        .frame(width: 82, alignment: .trailing)
                } else {
                    Text("Paused")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundStyle(amber)
                }

                HStack(spacing: 8) {
                    Button(intent: TogglePauseFocusIntent()) {
                        Image(systemName: context.state.isRunning ? "pause.fill" : "play.fill")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(cyan)
                            .frame(width: 26, height: 26)
                            .background(cyan.opacity(0.18), in: Circle())
                    }
                    .buttonStyle(.plain)

                    Button(intent: EndFocusSessionIntent()) {
                        Image(systemName: "stop.fill")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(Color(red: 240 / 255, green: 112 / 255, blue: 108 / 255))
                            .frame(width: 26, height: 26)
                            .background(Color(red: 240 / 255, green: 112 / 255, blue: 108 / 255).opacity(0.18), in: Circle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(16)
        .background {
            LinearGradient(
                colors: [
                    Color(red: 11 / 255, green: 13 / 255, blue: 31 / 255),
                    phase.secondaryColor.opacity(0.85)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
        .activityBackgroundTint(Color(red: 11 / 255, green: 13 / 255, blue: 31 / 255).opacity(0.92))
        .activitySystemActionForegroundColor(.white)
    }
}

/// Compact multi-bar audio waveform glyph matching Screen 1 & Screen 2 Dynamic Island leading edge.
private struct MiniWaveformGlyph: View {
    let color: Color
    let isAnimating: Bool

    var body: some View {
        HStack(spacing: 1.8) {
            let heights: [CGFloat] = isAnimating ? [5, 11, 7, 13, 6] : [4, 7, 5, 7, 4]
            ForEach(0..<heights.count, id: \.self) { idx in
                Capsule()
                    .fill(color)
                    .frame(width: 2.0, height: heights[idx])
            }
        }
        .frame(height: 14)
    }
}
#endif
