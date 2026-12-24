import SwiftUI

struct SettingsView: View {
    @Environment(FocusTimerStore.self) private var timerStore
    @Environment(SpatialSoundscapeEngine.self) private var soundEngine

    let onOpenSoundMixer: () -> Void

    var body: some View {
        @Bindable var store = timerStore

        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Settings")
                        .font(SolsticeTypography.heroTitle)
                        .foregroundStyle(.white)
                    Text("Circadian theme, spatial audio & sync")
                        .font(SolsticeTypography.body)
                        .foregroundStyle(Color.white.opacity(0.75))
                }

                VStack(alignment: .leading, spacing: 14) {
                    Text("Circadian Phase")
                        .font(SolsticeTypography.cardTitle)
                        .foregroundStyle(.white)

                    Toggle("Auto-shift with local sun schedule", isOn: Binding(
                        get: { store.autoCircadianPhase },
                        set: { enabled in
                            if enabled {
                                store.enableAutoPhase()
                            } else {
                                store.autoCircadianPhase = false
                            }
                        }
                    ))
                    .tint(store.activePhase.accentColor)
                    .foregroundStyle(.white)

                    if !store.autoCircadianPhase {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 110), spacing: 10)], spacing: 10) {
                            ForEach(CircadianPhase.allCases) { phase in
                                let selected = phase == store.activePhase
                                Button {
                                    store.setManualPhase(phase)
                                } label: {
                                    HStack(spacing: 6) {
                                        Image(systemName: phase.symbolName)
                                            .font(.caption)
                                        Text(phase.displayName)
                                            .font(SolsticeTypography.caption)
                                    }
                                    .foregroundStyle(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background {
                                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                                            .fill(selected ? phase.primaryColor.opacity(0.55) : Color.white.opacity(0.08))
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(18)
                .liquidGlassCard(cornerRadius: 24)

                VStack(alignment: .leading, spacing: 14) {
                    Text("Experience & Audio")
                        .font(SolsticeTypography.cardTitle)
                        .foregroundStyle(.white)

                    Toggle("Core Haptics breath & session cues", isOn: $store.hapticsEnabled)
                        .tint(store.activePhase.accentColor)
                        .foregroundStyle(.white)

                    Button {
                        onOpenSoundMixer()
                    } label: {
                        HStack {
                            Label("3D Spatial Azimuth Mixer", systemImage: "waveform.circle.fill")
                                .font(SolsticeTypography.body)
                                .foregroundStyle(.white)
                            Spacer()
                            Text(soundEngine.isPlaying ? soundEngine.dominantTrackLabel : "Configure")
                                .font(SolsticeTypography.caption)
                                .foregroundStyle(SolsticePalette.cyanGlow)
                            Image(systemName: "chevron.right")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Color.white.opacity(0.55))
                        }
                        .padding(.top, 4)
                    }
                    .buttonStyle(.plain)
                }
                .padding(18)
                .liquidGlassCard(cornerRadius: 24)

                VStack(alignment: .leading, spacing: 12) {
                    Text("Ecosystem Sync")
                        .font(SolsticeTypography.cardTitle)
                        .foregroundStyle(.white)

                    statusRow(
                        label: "SwiftData + CloudKit",
                        value: "Local-first · Automatic",
                        symbol: "icloud.fill"
                    )
                    statusRow(
                        label: "Apple Watch",
                        value: store.watchManager.isReachable
                            ? "Live Connected"
                            : (store.watchManager.isPaired ? "Paired" : "Not Paired"),
                        symbol: "applewatch"
                    )
                    statusRow(
                        label: "Dynamic Island & StandBy",
                        value: "App Group Synced",
                        symbol: "platter.filled.top.iphone"
                    )
                }
                .padding(18)
                .liquidGlassCard(cornerRadius: 24)
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 24)
        }
    }

    private func statusRow(label: String, value: String, symbol: String) -> some View {
        HStack {
            Label(label, systemImage: symbol)
                .font(SolsticeTypography.body)
                .foregroundStyle(.white)
            Spacer()
            Text(value)
                .font(SolsticeTypography.caption)
                .foregroundStyle(Color.white.opacity(0.75))
        }
    }
}
