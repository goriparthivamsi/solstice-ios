import SwiftUI

struct SoundscapeMixerView: View {
    @Environment(SpatialSoundscapeEngine.self) private var soundEngine
    @Environment(FocusTimerStore.self) private var timerStore

    var body: some View {
        @Bindable var engine = soundEngine

        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Soundscape")
                            .font(SolsticeTypography.heroTitle)
                            .foregroundStyle(.white)
                        Text("Spatial 3D procedural textures")
                            .font(SolsticeTypography.body)
                            .foregroundStyle(Color.white.opacity(0.75))
                    }
                    Spacer()
                    Button {
                        engine.togglePlayback()
                    } label: {
                        Image(systemName: engine.isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 52, height: 52)
                            .liquidGlassCard(cornerRadius: 26, tintOpacity: engine.isPlaying ? 0.28 : 0.14)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(engine.isPlaying ? "Pause mixer" : "Play mixer")
                }

                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("Master Level")
                            .font(SolsticeTypography.cardTitle)
                            .foregroundStyle(.white)
                        Spacer()
                        Text("\(Int((engine.masterVolume * 100).rounded()))%")
                            .font(SolsticeTypography.monoMetric)
                            .foregroundStyle(timerStore.activePhase.accentColor)
                    }
                    Slider(value: $engine.masterVolume, in: 0...1)
                        .tint(timerStore.activePhase.accentColor)
                }
                .padding(18)
                .liquidGlassCard(cornerRadius: 24)

                ForEach(engine.channels) { channel in
                    channelCard(channel: channel)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 18)
            .padding(.bottom, 24)
        }
    }

    private func channelCard(channel: SoundscapeChannelState) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                Image(systemName: channel.kind.symbolName)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(channel.isMuted ? Color.white.opacity(0.4) : timerStore.activePhase.accentColor)
                    .frame(width: 40, height: 40)
                    .background(Color.white.opacity(0.12), in: Circle())

                VStack(alignment: .leading, spacing: 2) {
                    Text(channel.kind.title)
                        .font(SolsticeTypography.cardTitle)
                        .foregroundStyle(.white)
                    Text(channel.kind.subtitle)
                        .font(SolsticeTypography.caption)
                        .foregroundStyle(Color.white.opacity(0.72))
                }

                Spacer()

                Button {
                    soundEngine.toggleMute(for: channel.kind)
                } label: {
                    Image(systemName: channel.isMuted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(channel.isMuted ? Color.white.opacity(0.45) : .white)
                        .frame(width: 36, height: 36)
                        .background(Color.white.opacity(0.12), in: Circle())
                }
                .buttonStyle(.plain)
            }

            VStack(spacing: 8) {
                HStack {
                    Text("Volume")
                        .font(SolsticeTypography.caption)
                        .foregroundStyle(Color.white.opacity(0.72))
                    Spacer()
                    Text("\(Int((channel.volume * 100).rounded()))%")
                        .font(SolsticeTypography.monoMetric)
                        .foregroundStyle(.white)
                }
                Slider(
                    value: Binding(
                        get: { channel.volume },
                        set: { soundEngine.setVolume($0, for: channel.kind) }
                    ),
                    in: 0...1
                )
                .tint(timerStore.activePhase.accentColor)
                .disabled(channel.isMuted)

                HStack {
                    Text("Spatial Angle")
                        .font(SolsticeTypography.caption)
                        .foregroundStyle(Color.white.opacity(0.72))
                    Spacer()
                    Text("\(Int(channel.azimuthDegrees.rounded()))°")
                        .font(SolsticeTypography.monoMetric)
                        .foregroundStyle(.white)
                }
                Slider(
                    value: Binding(
                        get: { channel.azimuthDegrees },
                        set: { soundEngine.setAzimuth($0, for: channel.kind) }
                    ),
                    in: -90...90
                )
                .tint(Color.white.opacity(0.85))
            }
        }
        .padding(18)
        .liquidGlassCard(cornerRadius: 24)
    }
}
