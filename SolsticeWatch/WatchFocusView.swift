import SwiftUI

struct WatchFocusView: View {
    @Environment(WatchConnectivityClient.self) private var client

    private let obsidian = Color(red: 9 / 255, green: 11 / 255, blue: 26 / 255)
    private let amber = Color(red: 247 / 255, green: 197 / 255, blue: 124 / 255)
    private let cyan = Color(red: 92 / 255, green: 225 / 255, blue: 230 / 255)
    private let violet = Color(red: 155 / 255, green: 114 / 255, blue: 242 / 255)
    private let coral = Color(red: 240 / 255, green: 112 / 255, blue: 108 / 255)

    var body: some View {
        let phase = client.currentPhase

        ZStack {
            LinearGradient(
                colors: [obsidian, phase.secondaryColor.opacity(0.95)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 10) {
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.16), lineWidth: 7)

                    Circle()
                        .trim(from: 0, to: client.payload.isRunning ? max(0.06, client.payload.progress) : Double(client.payload.energyPercent) / 100.0)
                        .stroke(
                            AngularGradient(
                                colors: client.payload.isRunning
                                    ? [cyan, Color(red: 135 / 255, green: 214 / 255, blue: 255 / 255), cyan]
                                    : [amber, violet, amber],
                                center: .center
                            ),
                            style: StrokeStyle(lineWidth: 7, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                        .animation(.easeInOut(duration: 0.35), value: client.payload.progress)

                    VStack(spacing: 2) {
                        Text(client.formattedRemaining)
                            .font(.system(size: 25, weight: .bold, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(.white)
                            .contentTransition(.numericText())

                        Text(client.payload.isRunning ? client.payload.sessionTitle : "\(client.payload.energyPercent)% Peak")
                            .font(.system(size: 10.5, weight: .medium, design: .rounded))
                            .foregroundStyle(Color.white.opacity(0.78))
                            .lineLimit(1)
                    }
                }
                .frame(width: 118, height: 118)

                HStack(spacing: 14) {
                    Button {
                        client.send(command: .end)
                    } label: {
                        Image(systemName: "stop.fill")
                            .foregroundStyle(coral)
                    }
                    .buttonStyle(.bordered)
                    .tint(coral.opacity(0.25))
                    .accessibilityLabel("End focus session")

                    Button {
                        client.send(command: client.payload.isRunning ? .pause : .start)
                    } label: {
                        Image(systemName: client.payload.isRunning ? "pause.fill" : "play.fill")
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(client.payload.isRunning ? cyan : amber)
                    .foregroundStyle(.black)
                    .accessibilityLabel(client.payload.isRunning ? "Pause focus session" : "Start focus session")
                }
            }
            .padding(.horizontal, 6)
        }
    }
}
