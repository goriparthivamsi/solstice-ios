import SwiftUI

enum SolsticeTab: String, CaseIterable, Identifiable {
    case home
    case focus
    case rhythm
    case settings

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home: return "Home"
        case .focus: return "Focus"
        case .rhythm: return "Rhythm"
        case .settings: return "Settings"
        }
    }

    var symbolName: String {
        switch self {
        case .home: return "sun.max.fill"
        case .focus: return "timer"
        case .rhythm: return "chart.xyaxis.line"
        case .settings: return "slider.horizontal.3"
        }
    }

    var lensGlowColor: Color {
        switch self {
        case .home: return SolsticePalette.amberBright
        case .focus: return SolsticePalette.cyanGlow
        case .rhythm: return SolsticePalette.softPeach
        case .settings: return Color.white
        }
    }
}

/// Floating detached Liquid Glass pill tab bar with magnified luminous selection lens
/// matching Screens 1 & 3 of the Solstice concept references.
struct FloatingPillTabBar: View {
    @Binding var selection: SolsticeTab
    @Namespace private var pillNamespace

    var body: some View {
        HStack(spacing: 4) {
            ForEach(SolsticeTab.allCases) { tab in
                let isSelected = tab == selection
                Button {
                    guard selection != tab else { return }
                    withAnimation(.spring(response: 0.22, dampingFraction: 0.86)) {
                        selection = tab
                    }
                } label: {
                    Image(systemName: tab.symbolName)
                        .font(.system(size: isSelected ? 21 : 19, weight: isSelected ? .semibold : .regular))
                        .symbolRenderingMode(.hierarchical)
                        .foregroundStyle(isSelected ? Color.white : Color.white.opacity(0.62))
                        .frame(maxWidth: .infinity)
                        .frame(height: 46)
                        .background {
                            if isSelected {
                                Capsule()
                                    .fill(
                                        RadialGradient(
                                            colors: [
                                                tab.lensGlowColor.opacity(0.42),
                                                Color.white.opacity(0.16),
                                                Color.white.opacity(0.06)
                                            ],
                                            center: .center,
                                            startRadius: 2,
                                            endRadius: 36
                                        )
                                    )
                                    .overlay {
                                        Capsule()
                                            .strokeBorder(
                                                LinearGradient(
                                                    colors: [
                                                        Color.white.opacity(0.75),
                                                        tab.lensGlowColor.opacity(0.55),
                                                        Color.white.opacity(0.20)
                                                    ],
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                ),
                                                lineWidth: 1.1
                                            )
                                    }
                                    .shadow(color: tab.lensGlowColor.opacity(0.45), radius: 14, x: 0, y: 2)
                                    .matchedGeometryEffect(id: "activeTabLens", in: pillNamespace)
                            }
                        }
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tab.title)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .frame(maxWidth: 312)
        .background {
            pillBackground
        }
        .padding(.bottom, 10)
    }

    @ViewBuilder
    private var pillBackground: some View {
        let capsule = Capsule()
        if #available(iOS 26.0, *) {
            capsule
                .fill(Color.white.opacity(0.06))
                .glassEffect(.regular, in: capsule)
                .overlay {
                    capsule
                        .strokeBorder(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.50),
                                    Color.white.opacity(0.12),
                                    Color.white.opacity(0.28)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.0
                        )
                }
                .shadow(color: Color.black.opacity(0.36), radius: 22, x: 0, y: 10)
                .allowsHitTesting(false)
        } else {
            capsule
                .fill(.ultraThinMaterial)
                .overlay {
                    capsule
                        .fill(
                            LinearGradient(
                                colors: [Color.white.opacity(0.16), Color.white.opacity(0.03)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                }
                .overlay {
                    capsule
                        .strokeBorder(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.50),
                                    Color.white.opacity(0.12),
                                    Color.white.opacity(0.28)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.0
                        )
                }
                .shadow(color: Color.black.opacity(0.36), radius: 26, x: 0, y: 12)
        }
    }
}
