import SwiftUI

struct RootTabView: View {
    @Environment(FocusTimerStore.self) private var timerStore
    @State private var selectedTab: SolsticeTab = .home
    @State private var showingSoundMixer = false

    init() {
        let args = ProcessInfo.processInfo.arguments
        if let tabIdx = args.firstIndex(of: "--tab"), args.indices.contains(tabIdx + 1) {
            let requested = args[tabIdx + 1]
            if let tab = SolsticeTab(rawValue: requested) {
                _selectedTab = State(initialValue: tab)
            }
        }
    }

    private var surfaceMode: SolsticeSurfaceMode {
        switch selectedTab {
        case .home:
            return .home(timerStore.activePhase)
        case .focus:
            return .activeFocus
        case .rhythm:
            return .rhythm
        case .settings:
            return .settings(timerStore.activePhase)
        }
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch selectedTab {
                case .home:
                    HomeDashboardView(
                        onOpenFocus: {
                            withAnimation(.spring(response: 0.36, dampingFraction: 0.82)) {
                                selectedTab = .focus
                            }
                        },
                        onOpenSoundMixer: {
                            showingSoundMixer = true
                        },
                        onOpenSettings: {
                            withAnimation(.spring(response: 0.36, dampingFraction: 0.82)) {
                                selectedTab = .settings
                            }
                        }
                    )
                case .focus:
                    FocusView(onBack: {
                        withAnimation(.spring(response: 0.36, dampingFraction: 0.82)) {
                            selectedTab = .home
                        }
                    })
                case .rhythm:
                    RhythmInsightsView()
                case .settings:
                    SettingsView(onOpenSoundMixer: {
                        showingSoundMixer = true
                    })
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .safeAreaInset(edge: .bottom) {
                if selectedTab != .focus {
                    Color.clear.frame(height: 80)
                }
            }

            if selectedTab != .focus {
                FloatingPillTabBar(selection: $selectedTab)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .background {
            CircadianMeshBackground(mode: surfaceMode)
                .ignoresSafeArea()
        }
        .onChange(of: timerStore.isPresentingFocusSession) { _, presenting in
            if presenting {
                withAnimation(.spring(response: 0.36, dampingFraction: 0.82)) {
                    selectedTab = .focus
                }
                timerStore.isPresentingFocusSession = false
            }
        }
        .onOpenURL { url in
            guard url.scheme == "solstice" else { return }
            withAnimation(.spring(response: 0.36, dampingFraction: 0.82)) {
                switch url.host {
                case "home":
                    selectedTab = .home
                case "focus":
                    selectedTab = .focus
                case "rhythm":
                    selectedTab = .rhythm
                case "settings":
                    selectedTab = .settings
                default:
                    break
                }
            }
        }
        .sheet(isPresented: $showingSoundMixer) {
            NavigationStack {
                ZStack {
                    CircadianMeshBackground(mode: .activeFocus)
                    SoundscapeMixerView()
                }
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Done") {
                            showingSoundMixer = false
                        }
                        .foregroundStyle(.white)
                    }
                }
            }
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
        }
    }
}
