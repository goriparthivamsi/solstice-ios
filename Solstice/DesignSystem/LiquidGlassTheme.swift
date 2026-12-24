import SwiftUI

/// Semantic color tokens mirroring `docs/styles.css` and the three Solstice concept screens.
enum SolsticePalette {
    // Screen 1 — Home Dashboard
    static let obsidianIndigo = Color(red: 9 / 255, green: 11 / 255, blue: 26 / 255)       // #090B1A
    static let obsidianDeep = Color(red: 11 / 255, green: 13 / 255, blue: 31 / 255)        // #0B0D1F
    static let amberGlow = Color(red: 242 / 255, green: 157 / 255, blue: 75 / 255)         // #F29D4B
    static let amberBright = Color(red: 247 / 255, green: 197 / 255, blue: 124 / 255)      // #F7C57C
    static let violetTwilight = Color(red: 75 / 255, green: 45 / 255, blue: 111 / 255)     // #4B2D6F
    static let violetGlow = Color(red: 170 / 255, green: 112 / 255, blue: 248 / 255)       // #AA70F8

    // Screen 2 — Active Focus
    static let oceanTealDeep = Color(red: 6 / 255, green: 26 / 255, blue: 36 / 255)        // #061A24
    static let twilightAurora = Color(red: 20 / 255, green: 38 / 255, blue: 70 / 255)      // #142646
    static let cyanGlow = Color(red: 92 / 255, green: 225 / 255, blue: 230 / 255)          // #5CE1E6
    static let skyMist = Color(red: 135 / 255, green: 214 / 255, blue: 255 / 255)          // #87D6FF
    static let coralEnd = Color(red: 240 / 255, green: 112 / 255, blue: 108 / 255)         // #F0706C

    // Screen 3 — Rhythm Insights
    static let midnightPlum = Color(red: 29 / 255, green: 19 / 255, blue: 46 / 255)        // #1D132E
    static let softPeach = Color(red: 232 / 255, green: 155 / 255, blue: 130 / 255)        // #E89B82
    static let splineAmber = Color(red: 247 / 255, green: 185 / 255, blue: 85 / 255)       // #F7B955
    static let splineCoral = Color(red: 240 / 255, green: 128 / 255, blue: 110 / 255)      // #F0806E
    static let splineViolet = Color(red: 155 / 255, green: 114 / 255, blue: 242 / 255)     // #9B72F2
    static let deltaGreen = Color(red: 82 / 255, green: 214 / 255, blue: 138 / 255)        // #52D68A
}

enum SolsticeSurfaceMode: Equatable {
    case home(CircadianPhase)
    case activeFocus
    case rhythm
    case settings(CircadianPhase)
}

/// Animated atmospheric backdrop adapting seamlessly across Home (obsidian-amber-violet),
/// Active Focus (ocean-teal aurora), and Rhythm Insights (midnight-plum to soft-peach).
struct CircadianMeshBackground: View {
    let mode: SolsticeSurfaceMode
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 24.0, paused: reduceMotion)) { context in
            let t = reduceMotion ? 0.0 : context.date.timeIntervalSinceReferenceDate
            let swayX = Float(0.045 * sin(t * 0.18))
            let swayY = Float(0.04 * cos(t * 0.14))

            ZStack {
                MeshGradient(
                    width: 3,
                    height: 3,
                    points: [
                        SIMD2<Float>(0.0, 0.0),
                        SIMD2<Float>(0.5 + swayX, 0.0),
                        SIMD2<Float>(1.0, 0.0),
                        SIMD2<Float>(0.0, 0.5 - swayY),
                        SIMD2<Float>(0.5 - swayX, 0.5 + swayY),
                        SIMD2<Float>(1.0, 0.5 + swayY),
                        SIMD2<Float>(0.0, 1.0),
                        SIMD2<Float>(0.5 + swayX, 1.0),
                        SIMD2<Float>(1.0, 1.0)
                    ],
                    colors: palette(for: mode)
                )
                .ignoresSafeArea()

                if case .activeFocus = mode {
                    // Luminous diagonal ocean-teal aurora veil behind the breathing sphere.
                    auroraVeil(time: t)
                }

                // Soft vignette keeps foreground refractive glass cards crisp and legible.
                RadialGradient(
                    colors: [
                        Color.clear,
                        Color.black.opacity(0.32)
                    ],
                    center: .center,
                    startRadius: 140,
                    endRadius: 680
                )
                .ignoresSafeArea()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipped()
        }
        .animation(.easeInOut(duration: 0.9), value: mode)
    }

    @ViewBuilder
    private func auroraVeil(time: TimeInterval) -> some View {
        let drift = CGFloat(sin(time * 0.22) * 18)
        ZStack {
            Ellipse()
                .fill(
                    LinearGradient(
                        colors: [
                            SolsticePalette.cyanGlow.opacity(0.24),
                            SolsticePalette.skyMist.opacity(0.08),
                            Color.clear
                        ],
                        startPoint: .topTrailing,
                        endPoint: .bottomLeading
                    )
                )
                .frame(width: 520, height: 220)
                .rotationEffect(.degrees(-28))
                .offset(x: 80 + drift, y: -120 - drift * 0.5)
                .blur(radius: 48)

            Ellipse()
                .fill(
                    LinearGradient(
                        colors: [
                            Color.clear,
                            SolsticePalette.cyanGlow.opacity(0.18),
                            SolsticePalette.twilightAurora.opacity(0.25)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 480, height: 200)
                .rotationEffect(.degrees(-32))
                .offset(x: -70 - drift, y: 180 + drift * 0.4)
                .blur(radius: 52)
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }

    private func palette(for mode: SolsticeSurfaceMode) -> [Color] {
        switch mode {
        case .home(let phase), .settings(let phase):
            return homePalette(for: phase)
        case .activeFocus:
            return [
                Color(red: 0.02, green: 0.08, blue: 0.13),
                SolsticePalette.twilightAurora,
                Color(red: 0.04, green: 0.17, blue: 0.24),
                SolsticePalette.oceanTealDeep,
                Color(red: 0.06, green: 0.24, blue: 0.32),
                Color(red: 0.05, green: 0.16, blue: 0.26),
                Color(red: 0.02, green: 0.07, blue: 0.11),
                Color(red: 0.05, green: 0.19, blue: 0.25),
                Color(red: 0.03, green: 0.10, blue: 0.16)
            ]
        case .rhythm:
            return [
                Color(red: 0.11, green: 0.07, blue: 0.17),
                SolsticePalette.midnightPlum,
                Color(red: 0.16, green: 0.10, blue: 0.25),
                Color(red: 0.24, green: 0.14, blue: 0.24),
                Color(red: 0.18, green: 0.12, blue: 0.28),
                Color(red: 0.15, green: 0.11, blue: 0.26),
                Color(red: 0.15, green: 0.10, blue: 0.22),
                Color(red: 0.26, green: 0.17, blue: 0.28),
                SolsticePalette.softPeach.opacity(0.68)
            ]
        }
    }

    private func homePalette(for phase: CircadianPhase) -> [Color] {
        switch phase {
        case .dawn:
            return [
                SolsticePalette.obsidianIndigo,
                Color(red: 0.14, green: 0.14, blue: 0.26),
                Color(red: 0.22, green: 0.18, blue: 0.34),
                Color(red: 0.42, green: 0.27, blue: 0.18),
                Color(red: 0.26, green: 0.18, blue: 0.32),
                SolsticePalette.violetTwilight,
                Color(red: 0.32, green: 0.20, blue: 0.14),
                SolsticePalette.obsidianDeep,
                Color(red: 0.16, green: 0.12, blue: 0.26)
            ]
        case .daylight:
            return [
                SolsticePalette.obsidianIndigo,
                Color(red: 0.12, green: 0.15, blue: 0.28),
                Color(red: 0.16, green: 0.20, blue: 0.36),
                Color(red: 0.44, green: 0.29, blue: 0.16),
                Color(red: 0.24, green: 0.19, blue: 0.34),
                Color(red: 0.28, green: 0.20, blue: 0.44),
                Color(red: 0.36, green: 0.23, blue: 0.13),
                SolsticePalette.obsidianDeep,
                Color(red: 0.13, green: 0.12, blue: 0.26)
            ]
        case .goldenHour:
            // Signature Screen 1 palette: obsidian-indigo -> warm amber glow -> twilight violet
            return [
                SolsticePalette.obsidianIndigo,
                Color(red: 0.10, green: 0.12, blue: 0.24),
                Color(red: 0.15, green: 0.18, blue: 0.34),
                Color(red: 0.38, green: 0.24, blue: 0.14),
                Color(red: 0.22, green: 0.15, blue: 0.32),
                SolsticePalette.violetTwilight,
                Color(red: 0.42, green: 0.25, blue: 0.13),
                SolsticePalette.obsidianDeep,
                Color(red: 0.14, green: 0.10, blue: 0.24)
            ]
        case .twilight:
            return [
                SolsticePalette.obsidianIndigo,
                Color(red: 0.12, green: 0.11, blue: 0.25),
                Color(red: 0.18, green: 0.14, blue: 0.34),
                Color(red: 0.26, green: 0.17, blue: 0.28),
                SolsticePalette.violetTwilight,
                Color(red: 0.22, green: 0.15, blue: 0.40),
                Color(red: 0.18, green: 0.13, blue: 0.24),
                SolsticePalette.obsidianDeep,
                Color(red: 0.10, green: 0.08, blue: 0.20)
            ]
        case .night:
            return [
                Color(red: 0.03, green: 0.04, blue: 0.10),
                SolsticePalette.obsidianIndigo,
                Color(red: 0.09, green: 0.11, blue: 0.24),
                SolsticePalette.obsidianDeep,
                Color(red: 0.11, green: 0.12, blue: 0.26),
                Color(red: 0.14, green: 0.12, blue: 0.30),
                Color(red: 0.04, green: 0.05, blue: 0.12),
                Color(red: 0.06, green: 0.07, blue: 0.16),
                Color(red: 0.08, green: 0.08, blue: 0.20)
            ]
        }
    }
}

/// Translucent refractive glass surface adopting native iOS 26 `.glassEffect(...)`
/// with a layered specular-rimmed fallback on iOS 18–25.
struct LiquidGlassCardModifier: ViewModifier {
    var cornerRadius: CGFloat = 26
    var tintColor: Color = .white
    var tintOpacity: Double = 0.10
    var interactive: Bool = false

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        if #available(iOS 26.0, *) {
            content
                .background {
                    shape
                        .fill(
                            LinearGradient(
                                colors: [
                                    tintColor.opacity(tintOpacity),
                                    Color.white.opacity(0.03),
                                    Color.black.opacity(0.14)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
                .glassEffect(interactive ? .regular.interactive() : .regular, in: shape)
                .overlay {
                    specularBorder(shape: shape)
                }
                .shadow(color: Color.black.opacity(0.28), radius: 22, x: 0, y: 12)
        } else {
            content
                .background {
                    shape
                        .fill(.ultraThinMaterial)
                        .overlay {
                            shape
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            tintColor.opacity(tintOpacity),
                                            Color.white.opacity(0.03),
                                            Color.black.opacity(0.16)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        }
                }
                .overlay {
                    specularBorder(shape: shape)
                }
                .shadow(color: Color.black.opacity(0.28), radius: 22, x: 0, y: 12)
        }
    }

    private func specularBorder(shape: RoundedRectangle) -> some View {
        shape
            .strokeBorder(
                LinearGradient(
                    colors: [
                        Color.white.opacity(0.46),
                        Color.white.opacity(0.15),
                        Color.white.opacity(0.04),
                        Color.white.opacity(0.24)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: 1.0
            )
    }
}

/// Circular refractive glass chrome button (back button, profile button, settings mixer button).
struct LiquidGlassCircleButtonModifier: ViewModifier {
    var size: CGFloat = 42
    var rimColor: Color = .white
    var glowOpacity: Double = 0.0

    func body(content: Content) -> some View {
        let circle = Circle()
        Group {
            if #available(iOS 26.0, *) {
                content
                    .frame(width: size, height: size)
                    .glassEffect(.regular.interactive(), in: circle)
                    .overlay {
                        circle
                            .strokeBorder(
                                LinearGradient(
                                    colors: [
                                        rimColor.opacity(0.55),
                                        rimColor.opacity(0.16),
                                        rimColor.opacity(0.32)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.0
                            )
                    }
            } else {
                content
                    .frame(width: size, height: size)
                    .background(.ultraThinMaterial, in: circle)
                    .overlay {
                        circle
                            .strokeBorder(
                                LinearGradient(
                                    colors: [
                                        rimColor.opacity(0.55),
                                        rimColor.opacity(0.16),
                                        rimColor.opacity(0.32)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.0
                            )
                    }
            }
        }
        .shadow(color: rimColor.opacity(glowOpacity), radius: 14, x: 0, y: 0)
    }
}

extension View {
    func liquidGlassCard(
        cornerRadius: CGFloat = 26,
        tintColor: Color = .white,
        tintOpacity: Double = 0.10,
        interactive: Bool = false
    ) -> some View {
        modifier(
            LiquidGlassCardModifier(
                cornerRadius: cornerRadius,
                tintColor: tintColor,
                tintOpacity: tintOpacity,
                interactive: interactive
            )
        )
    }

    func liquidGlassCircleButton(
        size: CGFloat = 42,
        rimColor: Color = .white,
        glowOpacity: Double = 0.0
    ) -> some View {
        modifier(
            LiquidGlassCircleButtonModifier(
                size: size,
                rimColor: rimColor,
                glowOpacity: glowOpacity
            )
        )
    }
}
