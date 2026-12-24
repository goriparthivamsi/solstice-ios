import SwiftData
import SwiftUI

/// Screen 2 — Active Focus Session aligned with `design-references/screen-2-active-focus.jpg`.
struct FocusView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(FocusTimerStore.self) private var timerStore
    @Environment(SpatialSoundscapeEngine.self) private var soundEngine

    let onBack: () -> Void
    @State private var showingAdvancedMixer = false

    var body: some View {
        VStack(spacing: 0) {
            topChrome
                .padding(.horizontal, 20)
                .padding(.top, 8)

            Spacer(minLength: 8)

            BreathingOrbView(
                progress: timerStore.progress,
                isRunning: timerStore.isRunning,
                formattedTime: timerStore.formattedRemaining,
                sessionTitle: timerStore.selectedPreset.title,
                sessionCountText: "Session \(timerStore.sessionIndex) of \(timerStore.sessionTotal)"
            )
            .onTapGesture {
                timerStore.activeSoundscapeLabel = soundEngine.dominantTrackLabel
                timerStore.toggle(modelContext: modelContext)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Focus timer \(timerStore.formattedRemaining), \(timerStore.sessionProgressLabel)")
            .accessibilityHint("Double tap to \(timerStore.isRunning ? "pause" : "start") focus session")

            Spacer(minLength: 14)

            spatialSoundscapeSheet
                .padding(.horizontal, 20)

            transportControls
                .padding(.top, 22)
                .padding(.bottom, 18)
        }
        .sheet(isPresented: $showingAdvancedMixer) {
            NavigationStack {
                SoundscapeMixerView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background {
                        CircadianMeshBackground(mode: .activeFocus)
                    }
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button("Done") {
                                showingAdvancedMixer = false
                            }
                            .foregroundStyle(.white)
                        }
                    }
            }
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
        }
    }

    private var topChrome: some View {
        HStack {
            Button {
                onBack()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.9))
                    .liquidGlassCircleButton(size: 42)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Back to Dashboard")

            Spacer()

            Text("SOLSTICE")
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .tracking(4.2)
                .foregroundStyle(Color.white.opacity(0.88))

            Spacer()

            Button {
                showingAdvancedMixer = true
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(.white.opacity(0.9))
                    .liquidGlassCircleButton(size: 42)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Spatial Audio Settings")
        }
    }

    private var spatialSoundscapeSheet: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Image(systemName: "waveform")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(SolsticePalette.skyMist)
                Text("Spatial Soundscape")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.95))
                Spacer()
                Button {
                    soundEngine.togglePlayback()
                    timerStore.activeSoundscapeLabel = soundEngine.dominantTrackLabel
                    timerStore.syncSharedState()
                } label: {
                    Text(soundEngine.isPlaying ? "Live" : "Muted")
                        .font(.system(size: 11.5, weight: .semibold, design: .rounded))
                        .foregroundStyle(soundEngine.isPlaying ? SolsticePalette.cyanGlow : Color.white.opacity(0.55))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(soundEngine.isPlaying ? SolsticePalette.cyanGlow.opacity(0.16) : Color.white.opacity(0.08))
                        )
                }
                .buttonStyle(.plain)
            }

            VStack(spacing: 12) {
                ForEach(soundEngine.channels) { channel in
                    LiquidGlassChannelSlider(
                        kind: channel.kind,
                        value: Binding(
                            get: { Double(channel.volume) },
                            set: { newValue in
                                soundEngine.setVolume(Float(newValue), for: channel.kind)
                                if !soundEngine.isPlaying && newValue > 0.02 {
                                    soundEngine.start()
                                }
                                timerStore.activeSoundscapeLabel = soundEngine.dominantTrackLabel
                            }
                        )
                    )
                }
            }
        }
        .padding(18)
        .liquidGlassCard(cornerRadius: 26, tintColor: SolsticePalette.skyMist, tintOpacity: 0.09)
    }

    private var transportControls: some View {
        HStack(spacing: 26) {
            // Cyan-rimmed Pause / Resume button
            Button {
                timerStore.activeSoundscapeLabel = soundEngine.dominantTrackLabel
                timerStore.toggle(modelContext: modelContext)
            } label: {
                VStack(spacing: 5) {
                    Image(systemName: timerStore.isRunning ? "pause.fill" : "play.fill")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(SolsticePalette.cyanGlow)
                    Text(timerStore.isRunning ? "Pause" : "Resume")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(SolsticePalette.skyMist.opacity(0.92))
                }
                .frame(width: 78, height: 78)
                .background {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    SolsticePalette.cyanGlow.opacity(0.28),
                                    SolsticePalette.oceanTealDeep.opacity(0.55)
                                ],
                                center: .center,
                                startRadius: 6,
                                endRadius: 42
                            )
                        )
                }
                .liquidGlassCircleButton(
                    size: 78,
                    rimColor: SolsticePalette.cyanGlow,
                    glowOpacity: 0.45
                )
            }
            .buttonStyle(.plain)
            .accessibilityLabel(timerStore.isRunning ? "Pause focus session" : "Resume focus session")

            // Coral-red-rimmed End button
            Button {
                soundEngine.stop()
                timerStore.endSession(modelContext: modelContext)
                onBack()
            } label: {
                VStack(spacing: 5) {
                    Image(systemName: "stop.fill")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(SolsticePalette.coralEnd)
                    Text("End")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(SolsticePalette.coralEnd.opacity(0.92))
                }
                .frame(width: 78, height: 78)
                .background {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    SolsticePalette.coralEnd.opacity(0.26),
                                    Color(red: 0.18, green: 0.08, blue: 0.11).opacity(0.55)
                                ],
                                center: .center,
                                startRadius: 6,
                                endRadius: 42
                            )
                        )
                }
                .liquidGlassCircleButton(
                    size: 78,
                    rimColor: SolsticePalette.coralEnd,
                    glowOpacity: 0.42
                )
            }
            .buttonStyle(.plain)
            .accessibilityLabel("End focus session")
        }
    }
}

/// Custom tactile Liquid Glass capsule slider matching Screen 2's Soft Rain / Warm Vinyl / Alpine Wind rows.
private struct LiquidGlassChannelSlider: View {
    let kind: SoundscapeKind
    @Binding var value: Double

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let thumbWidth: CGFloat = 22
            let fillWidth = max(thumbWidth + 10, width * CGFloat(min(1.0, max(0.0, value))))

            ZStack(alignment: .leading) {
                // Frosted track capsule
                Capsule()
                    .fill(Color.white.opacity(0.08))
                    .overlay {
                        Capsule()
                            .strokeBorder(Color.white.opacity(0.20), lineWidth: 0.9)
                    }

                // Luminous filled bar
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [
                                kind.sliderStartColor.opacity(0.75),
                                kind.sliderEndColor.opacity(0.92)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: fillWidth)
                    .shadow(color: kind.sliderEndColor.opacity(0.32), radius: 10, y: 0)

                // Frosted glass pill thumb positioned at fill edge
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color.white.opacity(0.55), Color.white.opacity(0.18)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .overlay {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.75), lineWidth: 1.0)
                    }
                    .frame(width: thumbWidth, height: 34)
                    .shadow(color: Color.black.opacity(0.28), radius: 6, y: 2)
                    .offset(x: max(4, min(width - thumbWidth - 4, fillWidth - thumbWidth - 2)))

                // Track icon, title, and live percentage readout
                HStack(spacing: 10) {
                    Image(systemName: kind.symbolName)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 24)

                    Text(kind.title)
                        .font(.system(size: 14.5, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white)
                        .shadow(color: Color.black.opacity(0.25), radius: 2, y: 1)

                    Spacer()

                    Text("\(Int((value * 100).rounded()))%")
                        .font(SolsticeTypography.monoMetric)
                        .monospacedDigit()
                        .foregroundStyle(kind.percentageColor)
                }
                .padding(.horizontal, 14)
            }
            .contentShape(Capsule())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { gesture in
                        let ratio = Double(gesture.location.x / max(width, 1))
                        value = min(1.0, max(0.0, ratio))
                    }
            )
            .accessibilityRepresentation {
                Slider(value: $value, in: 0...1) {
                    Text(kind.title)
                }
            }
        }
        .frame(height: 44)
    }
}
