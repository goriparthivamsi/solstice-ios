import SwiftUI
import WidgetKit

struct SolsticeEntry: TimelineEntry {
    let date: Date
    let phase: CircadianPhase
    let snapshot: SharedTimerSnapshot
}

struct SolsticeTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> SolsticeEntry {
        SolsticeEntry(date: .now, phase: .goldenHour, snapshot: SharedTimerSnapshot())
    }

    func getSnapshot(in context: Context, completion: @escaping (SolsticeEntry) -> Void) {
        let snapshot = SharedTimerStore.load()
        let phase = CircadianPhase(rawValue: snapshot.phaseRawValue) ?? CircadianPhase.current()
        completion(SolsticeEntry(date: .now, phase: phase, snapshot: snapshot))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SolsticeEntry>) -> Void) {
        let now = Date.now
        let snapshot = SharedTimerStore.load()
        let entries: [SolsticeEntry] = (0..<6).compactMap { hourOffset in
            guard let date = Calendar.current.date(byAdding: .hour, value: hourOffset, to: now) else { return nil }
            return SolsticeEntry(
                date: date,
                phase: CircadianPhase.current(for: date),
                snapshot: snapshot
            )
        }
        let refresh = Calendar.current.date(byAdding: .minute, value: 30, to: now) ?? now.addingTimeInterval(1800)
        completion(Timeline(entries: entries, policy: .after(refresh)))
    }
}

struct SolsticeHomeWidgetView: View {
    let entry: SolsticeEntry
    @Environment(\.widgetFamily) private var family

    private let obsidian = Color(red: 9 / 255, green: 11 / 255, blue: 26 / 255)
    private let amber = Color(red: 247 / 255, green: 197 / 255, blue: 124 / 255)
    private let violet = Color(red: 155 / 255, green: 114 / 255, blue: 242 / 255)

    var body: some View {
        switch family {
        case .accessoryCircular:
            accessoryCircularView
        case .accessoryRectangular:
            accessoryRectangularView
        case .systemMedium:
            mediumWidgetView
        default:
            smallWidgetView
        }
    }

    private var smallWidgetView: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: entry.phase.symbolName)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(amber)
                Text(entry.phase.displayName.uppercased())
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .tracking(1.0)
                    .foregroundStyle(Color.white.opacity(0.76))
                Spacer()
            }

            Spacer()

            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.14), lineWidth: 7)
                Circle()
                    .trim(from: 0, to: Double(entry.snapshot.energyPercent) / 100.0)
                    .stroke(
                        AngularGradient(colors: [amber, violet, amber], center: .center),
                        style: StrokeStyle(lineWidth: 7, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))

                VStack(spacing: 1) {
                    if entry.snapshot.isRunning {
                        Text(timerInterval: Date.now...max(Date.now, entry.snapshot.endDate), countsDown: true)
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(.white)
                    } else {
                        Text("\(entry.snapshot.energyPercent)%")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(.white)
                    }
                    Text(entry.snapshot.isRunning ? entry.snapshot.sessionTitle : "Peak")
                        .font(.system(size: 9.5, weight: .medium, design: .rounded))
                        .foregroundStyle(Color.white.opacity(0.72))
                        .lineLimit(1)
                }
            }
            .frame(width: 82, height: 82)
            .frame(maxWidth: .infinity)

            Spacer()
        }
        .padding(12)
        .widgetURL(URL(string: "solstice://focus"))
        .containerBackground(for: .widget) {
            LinearGradient(
                colors: [obsidian, entry.phase.secondaryColor.opacity(0.95)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }

    private var mediumWidgetView: some View {
        HStack(spacing: 16) {
            // Glowing Circadian Energy Ring (StandBy & Home Screen friendly)
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.14), lineWidth: 9)
                Circle()
                    .trim(from: 0, to: Double(entry.snapshot.energyPercent) / 100.0)
                    .stroke(
                        AngularGradient(colors: [amber, violet, amber], center: .center),
                        style: StrokeStyle(lineWidth: 9, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))

                VStack(spacing: 1) {
                    Text("\(entry.snapshot.energyPercent)%")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(.white)
                    Text("Peak Focus")
                        .font(.system(size: 10, weight: .medium, design: .rounded))
                        .foregroundStyle(Color.white.opacity(0.75))
                }
            }
            .frame(width: 106, height: 106)

            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 5) {
                    Image(systemName: entry.phase.symbolName)
                        .foregroundStyle(amber)
                    Text(entry.phase.displayName.uppercased())
                        .font(.system(size: 10.5, weight: .bold, design: .rounded))
                        .tracking(1.1)
                        .foregroundStyle(Color.white.opacity(0.8))
                }

                if entry.snapshot.isRunning {
                    Text(timerInterval: Date.now...max(Date.now, entry.snapshot.endDate), countsDown: true)
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(amber)
                    Text("\(entry.snapshot.sessionTitle) · \(entry.snapshot.dominantSoundscape)")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(Color.white.opacity(0.75))
                        .lineLimit(1)
                } else {
                    Text("Solstice")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    Text(entry.phase.guidance)
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(Color.white.opacity(0.76))
                        .lineLimit(2)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .widgetURL(URL(string: "solstice://focus"))
        .containerBackground(for: .widget) {
            LinearGradient(
                colors: [obsidian, Color(red: 42 / 255, green: 26 / 255, blue: 54 / 255)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }

    private var accessoryCircularView: some View {
        Gauge(value: Double(entry.snapshot.energyPercent), in: 0...100) {
            Image(systemName: entry.phase.symbolName)
        } currentValueLabel: {
            Text("\(entry.snapshot.energyPercent)")
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .monospacedDigit()
        }
        .gaugeStyle(.accessoryCircular)
        .containerBackground(for: .widget) { Color.clear }
    }

    private var accessoryRectangularView: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 4) {
                Image(systemName: entry.phase.symbolName)
                Text(entry.snapshot.isRunning ? entry.snapshot.sessionTitle : entry.phase.focusHeadline)
                    .font(.headline)
            }
            if entry.snapshot.isRunning {
                Text(timerInterval: Date.now...max(Date.now, entry.snapshot.endDate), countsDown: true)
                    .font(.title3.monospacedDigit().weight(.bold))
            } else {
                Text("\(entry.snapshot.energyPercent)% · \(entry.phase.displayName)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .containerBackground(for: .widget) { Color.clear }
    }
}

struct SolsticeHomeWidget: Widget {
    let kind: String = "SolsticeHomeWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SolsticeTimelineProvider()) { entry in
            SolsticeHomeWidgetView(entry: entry)
        }
        .configurationDisplayName("Solstice Circadian")
        .description("Glanceable Circadian Energy Ring, active focus timer, and StandBy readiness.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular, .accessoryRectangular])
    }
}
