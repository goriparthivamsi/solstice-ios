import SwiftUI

/// Renders the breathing 3D Liquid Glass sphere orb driven by `BreathingOrb.metal`,
/// paired with luminous cyan/white caustic ribbons, floating bokeh dust, and centered spring timer.
struct BreathingOrbView: View {
    let progress: Double
    let isRunning: Bool
    let formattedTime: String
    let sessionTitle: String
    let sessionCountText: String
    var orbSize: CGFloat = 288

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let scale = orbSize / 288.0
        TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: reduceMotion)) { context in
            let t = reduceMotion
                ? 0.0
                : Float(context.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 3600))
            // 8-second smooth breath cycle (4s inhale / 4s exhale) when active.
            let breathSpeed: Float = isRunning ? 0.785 : 0.36
            let breath = reduceMotion ? Float(0.35) : Float(0.5 + 0.5 * sin(Double(t * breathSpeed)))

            ZStack {
                // Soft ambient outer bloom
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                SolsticePalette.cyanGlow.opacity(0.28 + Double(breath) * 0.10),
                                SolsticePalette.skyMist.opacity(0.10),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 92 * scale,
                            endRadius: 170 * scale
                        )
                    )
                    .frame(width: 332 * scale, height: 332 * scale)
                    .allowsHitTesting(false)

                // Floating ambient micro-sparkles around sphere
                orbBokehOverlay(time: Double(t), scale: scale)
                    .allowsHitTesting(false)

                // Stitchable Metal refractive glass orb (pass explicit float2 size matching BreathingOrb.metal)
                Rectangle()
                    .fill(Color.white)
                    .colorEffect(
                        ShaderLibrary.breathingOrb(
                            .float2(Float(orbSize), Float(orbSize)),
                            .float(t),
                            .float(Float(progress)),
                            .float(breath),
                            .color(SolsticePalette.cyanGlow),
                            .color(SolsticePalette.oceanTealDeep),
                            .color(SolsticePalette.skyMist)
                        )
                    )
                    .frame(width: orbSize, height: orbSize)
                    .accessibilityHidden(true)

                // Centered crisp countdown & session subtitle
                VStack(spacing: max(4, 8 * scale)) {
                    Text(formattedTime)
                        .font(.system(size: max(38, 56 * scale), weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(.white)
                        .contentTransition(.numericText())
                        .shadow(color: Color.black.opacity(0.35), radius: 10, y: 2)

                    HStack(spacing: 4) {
                        Text(sessionTitle)
                            .foregroundStyle(.white.opacity(0.92))
                        Circle()
                            .fill(SolsticePalette.cyanGlow)
                            .frame(width: 4, height: 4)
                        Text(sessionCountText)
                            .foregroundStyle(Color.white.opacity(0.76))
                    }
                    .font(.system(size: max(10.5, 13 * scale), weight: .medium, design: .rounded))
                    .lineLimit(1)
                    .minimumScaleFactor(0.82)
                    .frame(maxWidth: orbSize * 0.78)
                }
            }
            .frame(width: orbSize + 10, height: orbSize + 10)
        }
    }

    @ViewBuilder
    private func orbBokehOverlay(time: Double, scale: CGFloat) -> some View {
        let positions: [(CGFloat, CGFloat, CGFloat, Double)] = [
            (-126, -78, 3.2, 0.7),
            (132, -62, 2.8, 1.3),
            (-134, 68, 2.6, 2.1),
            (120, 86, 3.4, 0.4),
            (142, 8, 2.2, 1.8),
            (-104, 108, 2.4, 2.9)
        ]
        ZStack {
            ForEach(0..<positions.count, id: \.self) { idx in
                let item = positions[idx]
                let pulse = reduceMotion ? 0.55 : (0.35 + 0.45 * sin(time * 1.1 + item.3))
                Circle()
                    .fill(SolsticePalette.skyMist.opacity(pulse))
                    .frame(width: item.2, height: item.2)
                    .blur(radius: 0.6)
                    .offset(x: item.0 * scale, y: item.1 * scale)
            }
        }
    }
}
