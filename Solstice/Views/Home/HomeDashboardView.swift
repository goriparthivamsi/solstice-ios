import SwiftData
import SwiftUI

/// Screen 1 — Home Dashboard aligned with `design-references/screen-1-home-dashboard.jpg`.
struct HomeDashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(FocusTimerStore.self) private var timerStore
    @Environment(SpatialSoundscapeEngine.self) private var soundEngine

    let onOpenFocus: () -> Void
    let onOpenSoundMixer: () -> Void
    let onOpenSettings: () -> Void

    private var formattedDateString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE, MMM d"
        return formatter.string(from: .now)
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 22) {
                headerRow
                circadianEnergyRing
                quickLaunchTiles
                upNextTimelineCard
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 26)
        }
    }

    private var headerRow: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 3) {
                Text(CircadianPhase.greeting())
                    .font(SolsticeTypography.heroTitle)
                    .foregroundStyle(.white)
                Text(formattedDateString)
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.62))
            }

            Spacer()

            Button {
                onOpenSettings()
            } label: {
                Image(systemName: "person.circle")
                    .font(.system(size: 21, weight: .regular))
                    .foregroundStyle(Color.white.opacity(0.86))
                    .liquidGlassCircleButton(size: 44)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Profile and Settings")
        }
    }

    private var circadianEnergyRing: some View {
        Button {
            timerStore.activeSoundscapeLabel = soundEngine.dominantTrackLabel
            onOpenFocus()
        } label: {
            CircadianEnergyRingView(
                headline: timerStore.activePhase.focusHeadline,
                energyPercent: timerStore.circadianEnergyPercent,
                subtitle: timerStore.activePhase.peakSubtitle,
                reduceMotion: reduceMotion
            )
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(timerStore.activePhase.focusHeadline) \(timerStore.circadianEnergyPercent) percent. \(timerStore.activePhase.peakSubtitle)")
        .accessibilityHint("Double tap to open Active Focus")
        .padding(.vertical, 6)
    }

    private var quickLaunchTiles: some View {
        HStack(spacing: 14) {
            // Left tile: Deep Work · 45m (warm amber glass)
            Button {
                timerStore.activeSoundscapeLabel = soundEngine.dominantTrackLabel
                timerStore.launchQuickSession(title: "Deep Work", minutes: 45, modelContext: modelContext)
                onOpenFocus()
            } label: {
                VStack(alignment: .leading, spacing: 18) {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [
                                        SolsticePalette.amberBright.opacity(0.75),
                                        SolsticePalette.amberGlow.opacity(0.45)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .overlay {
                                Circle()
                                    .strokeBorder(Color.white.opacity(0.55), lineWidth: 0.9)
                            }
                            .shadow(color: SolsticePalette.amberGlow.opacity(0.5), radius: 12, y: 2)
                            .frame(width: 44, height: 44)

                        Image(systemName: "play.fill")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(.white)
                            .offset(x: 1.5)
                    }

                    VStack(alignment: .leading, spacing: 3) {
                        Text("Deep Work")
                            .font(SolsticeTypography.cardTitle)
                            .foregroundStyle(.white)
                        Text("45m")
                            .font(SolsticeTypography.caption)
                            .foregroundStyle(Color.white.opacity(0.68))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(18)
                .liquidGlassCard(
                    cornerRadius: 24,
                    tintColor: SolsticePalette.amberGlow,
                    tintOpacity: 0.22,
                    interactive: true
                )
            }
            .buttonStyle(.plain)

            // Right tile: Rain + Tape · Ambient Focus (twilight violet glass)
            Button {
                if !soundEngine.isPlaying {
                    soundEngine.setVolume(0.80, for: .softRain)
                    soundEngine.setVolume(0.50, for: .warmVinyl)
                    soundEngine.setVolume(0.15, for: .alpineWind)
                    soundEngine.start()
                } else {
                    onOpenSoundMixer()
                }
                timerStore.activeSoundscapeLabel = soundEngine.dominantTrackLabel
                timerStore.syncSharedState()
            } label: {
                VStack(alignment: .leading, spacing: 18) {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [
                                        SolsticePalette.violetGlow.opacity(0.72),
                                        SolsticePalette.violetTwilight.opacity(0.55)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .overlay {
                                Circle()
                                    .strokeBorder(Color.white.opacity(0.50), lineWidth: 0.9)
                            }
                            .shadow(color: SolsticePalette.violetGlow.opacity(0.45), radius: 12, y: 2)
                            .frame(width: 44, height: 44)

                        Image(systemName: soundEngine.isPlaying ? "waveform" : "waveform")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.white)
                            .symbolEffect(.variableColor.iterative, isActive: soundEngine.isPlaying && !reduceMotion)
                    }

                    VStack(alignment: .leading, spacing: 3) {
                        Text("Rain + Tape")
                            .font(SolsticeTypography.cardTitle)
                            .foregroundStyle(.white)
                        Text(soundEngine.isPlaying ? "Playing Now" : "Ambient Focus")
                            .font(SolsticeTypography.caption)
                            .foregroundStyle(soundEngine.isPlaying ? SolsticePalette.violetGlow : Color.white.opacity(0.68))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(18)
                .liquidGlassCard(
                    cornerRadius: 24,
                    tintColor: SolsticePalette.violetGlow,
                    tintOpacity: 0.18,
                    interactive: true
                )
            }
            .buttonStyle(.plain)
            .simultaneousGesture(
                LongPressGesture(minimumDuration: 0.45).onEnded { _ in
                    onOpenSoundMixer()
                }
            )
        }
    }

    private var upNextTimelineCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Up Next")
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)

            HStack(alignment: .top, spacing: 16) {
                ForEach(timerStore.upcomingBlocks) { block in
                    Button {
                        timerStore.launchQuickSession(
                            title: block.title,
                            minutes: block.minutes,
                            modelContext: modelContext
                        )
                        onOpenFocus()
                    } label: {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 7) {
                                Image(systemName: block.symbolName)
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundStyle(Color.white.opacity(0.70))
                                Text(block.title)
                                    .font(.system(size: 14.5, weight: .semibold, design: .rounded))
                                    .foregroundStyle(.white)
                                    .lineLimit(1)
                            }

                            HStack(spacing: 8) {
                                Rectangle()
                                    .fill(Color.white.opacity(0.22))
                                    .frame(width: 1, height: 14)
                                    .padding(.leading, 5)
                                Text(block.timeLabel)
                                    .font(.system(size: 12.5, weight: .medium, design: .rounded))
                                    .foregroundStyle(Color.white.opacity(0.62))
                            }

                            HStack(spacing: 8) {
                                Circle()
                                    .strokeBorder(Color.white.opacity(0.55), lineWidth: 1.2)
                                    .background(Circle().fill(Color.white.opacity(0.85)).padding(3))
                                    .frame(width: 11, height: 11)

                                GeometryReader { geo in
                                    ZStack(alignment: .leading) {
                                        Capsule()
                                            .fill(Color.white.opacity(0.14))
                                        Capsule()
                                            .fill(
                                                LinearGradient(
                                                    colors: [
                                                        Color.white.opacity(0.32),
                                                        Color.white.opacity(0.58)
                                                    ],
                                                    startPoint: .leading,
                                                    endPoint: .trailing
                                                )
                                            )
                                            .frame(width: max(18, geo.size.width * block.progressRatio))
                                    }
                                }
                                .frame(height: 6)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(18)
        .liquidGlassCard(cornerRadius: 24, tintColor: .white, tintOpacity: 0.08)
    }
}

/// Glowing translucent Circadian Energy Ring transitioning warm amber -> twilight violet
/// with floating bokeh sparkles matching `screen-1-home-dashboard.jpg`.
struct CircadianEnergyRingView: View {
    let headline: String
    let energyPercent: Int
    let subtitle: String
    let reduceMotion: Bool

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: reduceMotion)) { context in
            let t = reduceMotion ? 0.0 : context.date.timeIntervalSinceReferenceDate
            let progress = Double(energyPercent) / 100.0

            ZStack {
                // Warm amber-left to violet-right ambient atmospheric bloom behind ring
                Circle()
                    .fill(
                        AngularGradient(
                            colors: [
                                SolsticePalette.amberBright.opacity(0.32),
                                SolsticePalette.violetGlow.opacity(0.36),
                                SolsticePalette.amberGlow.opacity(0.28),
                                SolsticePalette.amberBright.opacity(0.32)
                            ],
                            center: .center,
                            startAngle: .degrees(-90),
                            endAngle: .degrees(270)
                        )
                    )
                    .frame(width: 266, height: 266)
                    .blur(radius: 34)
                    .opacity(0.75)

                // Floating subtle bokeh dust
                ringBokeh(time: t)

                // Outer frosted glass ring track
                Circle()
                    .stroke(Color.white.opacity(0.12), lineWidth: 22)
                    .frame(width: 246, height: 246)
                    .overlay {
                        Circle()
                            .stroke(Color.white.opacity(0.28), lineWidth: 1.0)
                            .frame(width: 268, height: 268)
                    }
                    .overlay {
                        Circle()
                            .stroke(Color.white.opacity(0.20), lineWidth: 1.0)
                            .frame(width: 224, height: 224)
                    }

                // Glowing active arc transitioning warm amber -> twilight violet -> luminous golden tip
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        AngularGradient(
                            gradient: Gradient(stops: [
                                .init(color: SolsticePalette.amberBright, location: 0.0),
                                .init(color: SolsticePalette.amberGlow, location: 0.20),
                                .init(color: SolsticePalette.violetGlow, location: 0.52),
                                .init(color: Color(red: 0.72, green: 0.48, blue: 0.96), location: 0.68),
                                .init(color: SolsticePalette.amberGlow, location: 0.85),
                                .init(color: SolsticePalette.amberBright, location: 1.0)
                            ]),
                            center: .center
                        ),
                        style: StrokeStyle(lineWidth: 14, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .frame(width: 246, height: 246)
                    .shadow(color: SolsticePalette.amberGlow.opacity(0.55), radius: 14, x: -6, y: 0)
                    .shadow(color: SolsticePalette.violetGlow.opacity(0.55), radius: 16, x: 8, y: 6)

                // Inner specular highlight bevel on active arc
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.78),
                                Color.white.opacity(0.28),
                                Color.white.opacity(0.65)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        style: StrokeStyle(lineWidth: 3.5, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .frame(width: 246, height: 246)

                // Center circadian telemetry
                VStack(spacing: 4) {
                    Text(headline)
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.92))

                    Text("\(energyPercent)%")
                        .font(SolsticeTypography.energyPercent)
                        .monospacedDigit()
                        .foregroundStyle(.white)
                        .contentTransition(.numericText())
                        .shadow(color: Color.black.opacity(0.25), radius: 8, y: 2)

                    Text(subtitle)
                        .font(.system(size: 12.5, weight: .medium, design: .rounded))
                        .foregroundStyle(Color.white.opacity(0.68))
                }
            }
            .frame(width: 280, height: 280)
        }
    }

    @ViewBuilder
    private func ringBokeh(time: TimeInterval) -> some View {
        let sparkles: [(CGFloat, CGFloat, CGFloat, Color, Double)] = [
            (-114, -74, 3.6, SolsticePalette.amberBright, 0.2),
            (108, -86, 3.0, SolsticePalette.amberBright, 1.4),
            (132, 34, 3.2, SolsticePalette.violetGlow, 2.3),
            (-92, 108, 3.5, SolsticePalette.amberGlow, 0.9),
            (84, 118, 2.8, SolsticePalette.violetGlow, 1.9),
            (-128, 22, 2.4, Color.white, 2.8)
        ]
        ZStack {
            ForEach(0..<sparkles.count, id: \.self) { idx in
                let sp = sparkles[idx]
                let alpha = reduceMotion ? 0.65 : (0.35 + 0.50 * sin(time * 1.2 + sp.4))
                Circle()
                    .fill(sp.3.opacity(alpha))
                    .frame(width: sp.2, height: sp.2)
                    .blur(radius: 0.6)
                    .offset(x: sp.0, y: sp.1)
            }
        }
    }
}
