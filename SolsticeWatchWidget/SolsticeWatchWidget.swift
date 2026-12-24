import SwiftUI
import WidgetKit

struct SolsticeWatchEntry: TimelineEntry {
    let date: Date
    let phase: CircadianPhase
    let energyPercent: Int
}

struct SolsticeWatchTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> SolsticeWatchEntry {
        SolsticeWatchEntry(date: .now, phase: .goldenHour, energyPercent: 84)
    }

    func getSnapshot(in context: Context, completion: @escaping (SolsticeWatchEntry) -> Void) {
        let phase = CircadianPhase.current()
        completion(SolsticeWatchEntry(date: .now, phase: phase, energyPercent: phase.baselineEnergyPercent))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SolsticeWatchEntry>) -> Void) {
        let now = Date.now
        let entries: [SolsticeWatchEntry] = (0..<6).compactMap { offset in
            guard let date = Calendar.current.date(byAdding: .hour, value: offset, to: now) else { return nil }
            let phase = CircadianPhase.current(for: date)
            return SolsticeWatchEntry(date: date, phase: phase, energyPercent: phase.baselineEnergyPercent)
        }
        let refresh = Calendar.current.date(byAdding: .hour, value: 1, to: now) ?? now.addingTimeInterval(3600)
        completion(Timeline(entries: entries, policy: .after(refresh)))
    }
}

struct SolsticeWatchComplicationView: View {
    let entry: SolsticeWatchEntry
    @Environment(\.widgetFamily) private var family

    private let amber = Color(red: 247 / 255, green: 197 / 255, blue: 124 / 255)
    private let violet = Color(red: 155 / 255, green: 114 / 255, blue: 242 / 255)

    var body: some View {
        switch family {
        case .accessoryCorner:
            Text("\(entry.energyPercent)%")
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .monospacedDigit()
                .widgetCurvesContent()
                .widgetLabel {
                    Gauge(value: Double(entry.energyPercent), in: 0...100) {
                        Text("Peak")
                    }
                    .tint(Gradient(colors: [amber, violet]))
                }
                .containerBackground(for: .widget) { Color.clear }

        case .accessoryRectangular:
            HStack(spacing: 8) {
                Gauge(value: Double(entry.energyPercent), in: 0...100) {
                    Image(systemName: entry.phase.symbolName)
                } currentValueLabel: {
                    Text("\(entry.energyPercent)")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                }
                .gaugeStyle(.accessoryCircular)
                .tint(Gradient(colors: [amber, violet]))

                VStack(alignment: .leading, spacing: 2) {
                    Text("Solstice")
                        .font(.headline)
                    Text("\(entry.phase.displayName) · \(entry.energyPercent)%")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
            }
            .containerBackground(for: .widget) { Color.clear }

        default:
            Gauge(value: Double(entry.energyPercent), in: 0...100) {
                Image(systemName: entry.phase.symbolName)
            } currentValueLabel: {
                Text("\(entry.energyPercent)")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .monospacedDigit()
            }
            .gaugeStyle(.accessoryCircular)
            .tint(Gradient(colors: [amber, violet]))
            .containerBackground(for: .widget) { Color.clear }
        }
    }
}

@main
struct SolsticeWatchComplication: Widget {
    let kind: String = "SolsticeWatchComplication"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SolsticeWatchTimelineProvider()) { entry in
            SolsticeWatchComplicationView(entry: entry)
        }
        .configurationDisplayName("Solstice Energy")
        .description("Circadian energy ring and active light phase for your watch face and Smart Stack.")
        .supportedFamilies([.accessoryCircular, .accessoryCorner, .accessoryRectangular])
    }
}
