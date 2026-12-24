import Charts
import SwiftData
import SwiftUI

/// Screen 3 — Rhythm Insights aligned with `design-references/screen-3-rhythm-insights.jpg`.
struct RhythmInsightsView: View {
    @Query(sort: \FocusSession.startedAt, order: .reverse) private var sessions: [FocusSession]
    @State private var selectedRange: TimeRange = .week
    @Namespace private var segmentNamespace

    enum TimeRange: String, CaseIterable, Identifiable {
        case day = "Day"
        case week = "Week"
        case month = "Month"
        var id: String { rawValue }
    }

    private struct SplinePoint: Identifiable {
        let id: Int
        let label: String
        let hours: Double
        let accentColor: Color
    }

    private struct PeakWindow: Identifiable {
        let id: String
        let title: String
        let rangeLabel: String
        let percent: Int
        let startColor: Color
        let endColor: Color
    }

    private var hasLoggedSessions: Bool {
        sessions.contains(where: \.isCompleted)
    }

    private var chartPoints: [SplinePoint] {
        switch selectedRange {
        case .day:
            let slots = [
                ("8a", 0.9, SolsticePalette.splineAmber),
                ("10a", 1.5, SolsticePalette.splineAmber),
                ("12p", 0.8, SolsticePalette.splineCoral),
                ("2p", 1.4, SolsticePalette.splineCoral),
                ("4p", 1.7, SolsticePalette.splineCoral),
                ("7p", 1.1, SolsticePalette.splineViolet),
                ("9p", 0.6, SolsticePalette.splineViolet)
            ]
            return slots.enumerated().map { idx, item in
                SplinePoint(id: idx, label: item.0, hours: item.1, accentColor: item.2)
            }
        case .week:
            if hasLoggedSessions {
                return computedWeeklyPoints
            }
            // Curated baseline curve matching Screen 3 reference (18.4 hrs total, amber -> coral -> violet).
            let baseline: [(String, Double, Color)] = [
                ("M", 1.4, SolsticePalette.splineAmber),
                ("T", 2.6, SolsticePalette.splineAmber),
                ("W", 1.9, SolsticePalette.splineCoral),
                ("T2", 3.0, SolsticePalette.splineCoral),
                ("F", 3.9, SolsticePalette.splineCoral),
                ("S", 2.4, SolsticePalette.splineViolet),
                ("S2", 3.2, SolsticePalette.splineViolet)
            ]
            return baseline.enumerated().map { idx, item in
                SplinePoint(id: idx, label: item.0, hours: item.1, accentColor: item.2)
            }
        case .month:
            let weeks: [(String, Double, Color)] = [
                ("W1", 14.2, SolsticePalette.splineAmber),
                ("W2", 16.5, SolsticePalette.splineAmber),
                ("W3", 15.8, SolsticePalette.splineCoral),
                ("W4", 18.4, SolsticePalette.splineViolet)
            ]
            return weeks.enumerated().map { idx, item in
                SplinePoint(id: idx, label: item.0, hours: item.1, accentColor: item.2)
            }
        }
    }

    private var computedWeeklyPoints: [SplinePoint] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let labels = ["M", "T", "W", "T2", "F", "S", "S2"]
        let colors: [Color] = [
            SolsticePalette.splineAmber,
            SolsticePalette.splineAmber,
            SolsticePalette.splineCoral,
            SolsticePalette.splineCoral,
            SolsticePalette.splineCoral,
            SolsticePalette.splineViolet,
            SolsticePalette.splineViolet
        ]

        return (0..<7).reversed().enumerated().map { idx, offset in
            let day = calendar.date(byAdding: .day, value: -offset, to: today) ?? today
            let nextDay = calendar.date(byAdding: .day, value: 1, to: day) ?? day
            let seconds = sessions
                .filter { $0.isCompleted && $0.startedAt >= day && $0.startedAt < nextDay }
                .reduce(0.0) { $0 + $1.completedDurationSeconds }
            return SplinePoint(
                id: idx,
                label: labels[idx],
                hours: max(0.2, seconds / 3600.0),
                accentColor: colors[idx]
            )
        }
    }

    private var totalHoursFormatted: String {
        let total = chartPoints.reduce(0.0) { $0 + $1.hours }
        return String(format: "%.1f hrs", total)
    }

    private var deltaSubtitle: String {
        switch selectedRange {
        case .day: return "deep focus vs yesterday"
        case .week: return "deep focus vs last week"
        case .month: return "deep focus vs last month"
        }
    }

    private var currentStreakDays: Int {
        guard hasLoggedSessions else { return 12 }
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        var streak = 0
        for offset in 0..<30 {
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today),
                  let nextDay = calendar.date(byAdding: .day, value: 1, to: day) else { break }
            let hasSession = sessions.contains { $0.isCompleted && $0.startedAt >= day && $0.startedAt < nextDay }
            if hasSession {
                streak += 1
            } else if offset > 0 {
                break
            }
        }
        return max(1, streak)
    }

    private var peakWindows: [PeakWindow] {
        [
            PeakWindow(
                id: "morning",
                title: "Morning",
                rangeLabel: "7:30 AM - 10:00 AM",
                percent: 84,
                startColor: Color(red: 0.96, green: 0.63, blue: 0.27),
                endColor: SolsticePalette.amberBright
            ),
            PeakWindow(
                id: "afternoon",
                title: "Afternoon",
                rangeLabel: "2:15 PM - 4:45 PM",
                percent: 72,
                startColor: Color(red: 0.93, green: 0.45, blue: 0.39),
                endColor: SolsticePalette.softPeach
            ),
            PeakWindow(
                id: "evening",
                title: "Evening",
                rangeLabel: "8:00 PM - 9:45 PM",
                percent: 48,
                startColor: Color(red: 0.52, green: 0.35, blue: 0.90),
                endColor: SolsticePalette.splineViolet
            )
        ]
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 14) {
                headerRow
                primaryChartCard
                metricTilesRow
                peakWindowsCard
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 22)
        }
    }

    private var headerRow: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Solstice")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.68))
                Text("Rhythm")
                    .font(SolsticeTypography.heroTitle)
                    .foregroundStyle(.white)
            }

            Spacer()

            // Liquid Glass segmented toggle: Day | Week | Month
            HStack(spacing: 2) {
                ForEach(TimeRange.allCases) { range in
                    let isSelected = range == selectedRange
                    Button {
                        guard selectedRange != range else { return }
                        withAnimation(.spring(response: 0.22, dampingFraction: 0.86)) {
                            selectedRange = range
                        }
                    } label: {
                        Text(range.rawValue)
                            .font(.system(size: 12.5, weight: isSelected ? .semibold : .medium, design: .rounded))
                            .lineLimit(1)
                            .fixedSize(horizontal: true, vertical: false)
                            .foregroundStyle(isSelected ? .white : Color.white.opacity(0.62))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6.5)
                            .background {
                                if isSelected {
                                    Capsule()
                                        .fill(
                                            LinearGradient(
                                                colors: [
                                                    Color.white.opacity(0.28),
                                                    SolsticePalette.softPeach.opacity(0.22)
                                                ],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .overlay {
                                            Capsule()
                                                .strokeBorder(Color.white.opacity(0.55), lineWidth: 0.9)
                                        }
                                        .shadow(color: SolsticePalette.softPeach.opacity(0.35), radius: 8)
                                        .matchedGeometryEffect(id: "rhythmSegment", in: segmentNamespace)
                                }
                            }
                            .contentShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(3)
            .background {
                Capsule()
                    .fill(Color.white.opacity(0.08))
                    .overlay {
                        Capsule()
                            .strokeBorder(Color.white.opacity(0.22), lineWidth: 0.9)
                    }
            }
        }
    }

    private var primaryChartCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(totalHoursFormatted)
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(.white)

            HStack(spacing: 8) {
                HStack(spacing: 4) {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .font(.system(size: 11, weight: .bold))
                    Text("+14%")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                }
                .foregroundStyle(SolsticePalette.deltaGreen)
                .padding(.horizontal, 8)
                .padding(.vertical, 3.5)
                .background(
                    Capsule()
                        .fill(SolsticePalette.deltaGreen.opacity(0.16))
                        .overlay {
                            Capsule()
                                .strokeBorder(SolsticePalette.deltaGreen.opacity(0.32), lineWidth: 0.6)
                        }
                )

                Text(deltaSubtitle)
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.68))
            }

            let splineGradient = LinearGradient(
                colors: [
                    SolsticePalette.splineAmber,
                    SolsticePalette.splineCoral,
                    SolsticePalette.splineViolet
                ],
                startPoint: .leading,
                endPoint: .trailing
            )

            Chart(chartPoints) { point in
                AreaMark(
                    x: .value("Slot", point.id),
                    y: .value("Hours", point.hours)
                )
                .interpolationMethod(.catmullRom)
                .foregroundStyle(
                    LinearGradient(
                        colors: [
                            SolsticePalette.splineCoral.opacity(0.32),
                            SolsticePalette.splineViolet.opacity(0.18),
                            Color.clear
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

                LineMark(
                    x: .value("Slot", point.id),
                    y: .value("Hours", point.hours)
                )
                .interpolationMethod(.catmullRom)
                .lineStyle(StrokeStyle(lineWidth: 3.0, lineCap: .round, lineJoin: .round))
                .foregroundStyle(splineGradient)

                PointMark(
                    x: .value("Slot", point.id),
                    y: .value("Hours", point.hours)
                )
                .symbol {
                    Circle()
                        .fill(point.accentColor)
                        .frame(width: 8, height: 8)
                        .overlay {
                            Circle()
                                .fill(Color.white.opacity(0.85))
                                .frame(width: 3.5, height: 3.5)
                        }
                        .shadow(color: point.accentColor.opacity(0.9), radius: 7)
                }
            }
            .chartYAxis {
                AxisMarks(values: .automatic(desiredCount: 4)) { _ in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.6, dash: [3, 4]))
                        .foregroundStyle(Color.white.opacity(0.12))
                }
            }
            .chartXAxis {
                AxisMarks(values: chartPoints.map(\.id)) { value in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [3, 4]))
                        .foregroundStyle(Color.white.opacity(0.08))
                    if let idx = value.as(Int.self), idx < chartPoints.count {
                        let raw = chartPoints[idx].label
                        let display = raw.hasSuffix("2") ? String(raw.dropLast()) : raw
                        AxisValueLabel {
                            Text(display)
                                .font(.system(size: 11.5, weight: .medium, design: .rounded))
                                .foregroundStyle(Color.white.opacity(0.58))
                        }
                    }
                }
            }
            .frame(height: 142)
            .padding(.top, 4)
        }
        .padding(16)
        .liquidGlassCard(cornerRadius: 24, tintColor: SolsticePalette.softPeach, tintOpacity: 0.08)
    }

    private var metricTilesRow: some View {
        HStack(spacing: 14) {
            // Left: Flame icon + circular dotted ring, 12 Days / Current Streak
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .center) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 26, weight: .semibold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [SolsticePalette.amberBright, SolsticePalette.splineCoral],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .shadow(color: SolsticePalette.amberGlow.opacity(0.5), radius: 8)

                    Spacer()

                    DottedStreakRingView(filledDots: 5, totalDots: 12)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("\(currentStreakDays) Days")
                        .font(.system(size: 23, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(.white)
                    Text("Current Streak")
                        .font(SolsticeTypography.caption)
                        .foregroundStyle(Color.white.opacity(0.64))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(15)
            .liquidGlassCard(cornerRadius: 22, tintColor: SolsticePalette.amberGlow, tintOpacity: 0.09)

            // Right: Crescent moon icon + partial violet ring, 9:30 PM / Wind Down
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .center) {
                    Image(systemName: "moon.fill")
                        .font(.system(size: 25, weight: .semibold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color(red: 0.78, green: 0.65, blue: 0.99), SolsticePalette.splineViolet],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(color: SolsticePalette.splineViolet.opacity(0.55), radius: 8)

                    Spacer()

                    ZStack {
                        Circle()
                            .stroke(Color.white.opacity(0.14), lineWidth: 4.5)
                        Circle()
                            .trim(from: 0, to: 0.72)
                            .stroke(
                                LinearGradient(
                                    colors: [SolsticePalette.splineViolet, Color(red: 0.78, green: 0.65, blue: 0.99)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                style: StrokeStyle(lineWidth: 4.5, lineCap: .round)
                            )
                            .rotationEffect(.degrees(-90))
                            .shadow(color: SolsticePalette.splineViolet.opacity(0.5), radius: 5)
                    }
                    .frame(width: 34, height: 34)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("9:30 PM")
                        .font(.system(size: 23, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(.white)
                    Text("Wind Down")
                        .font(SolsticeTypography.caption)
                        .foregroundStyle(Color.white.opacity(0.64))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(15)
            .liquidGlassCard(cornerRadius: 22, tintColor: SolsticePalette.splineViolet, tintOpacity: 0.11)
        }
    }

    private var peakWindowsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Peak Windows")
                .font(.system(size: 17, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)

            VStack(spacing: 12) {
                ForEach(peakWindows) { window in
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(window.title)
                                .font(.system(size: 14.5, weight: .semibold, design: .rounded))
                                .foregroundStyle(.white)
                            Text(window.rangeLabel)
                                .font(.system(size: 11.5, weight: .medium, design: .rounded))
                                .foregroundStyle(Color.white.opacity(0.56))
                                .lineLimit(1)
                        }
                        .frame(width: 118, alignment: .leading)

                        SegmentedGlowProgressBar(
                            ratio: Double(window.percent) / 100.0,
                            startColor: window.startColor,
                            endColor: window.endColor
                        )

                        Text("\(window.percent)%")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(window.endColor)
                            .frame(width: 38, alignment: .trailing)
                    }
                }
            }
        }
        .padding(16)
        .liquidGlassCard(cornerRadius: 24, tintColor: .white, tintOpacity: 0.08)
    }
}

/// Circular 12-dot streak ring matching Screen 3's Current Streak metric tile.
private struct DottedStreakRingView: View {
    let filledDots: Int
    let totalDots: Int

    var body: some View {
        ZStack {
            ForEach(0..<totalDots, id: \.self) { index in
                let angle = (Double(index) / Double(totalDots)) * 360.0 - 90.0
                let isFilled = index < filledDots
                Circle()
                    .fill(isFilled ? SolsticePalette.amberBright : Color.white.opacity(0.24))
                    .frame(width: isFilled ? 4.5 : 3.5, height: isFilled ? 4.5 : 3.5)
                    .shadow(color: isFilled ? SolsticePalette.amberGlow.opacity(0.8) : .clear, radius: 3)
                    .offset(y: -15)
                    .rotationEffect(.degrees(angle))
            }
        }
        .frame(width: 34, height: 34)
    }
}

/// Segmented glowing glass horizontal progress bar matching Screen 3's Peak Windows rows.
private struct SegmentedGlowProgressBar: View {
    let ratio: Double
    let startColor: Color
    let endColor: Color

    var body: some View {
        GeometryReader { geo in
            let clamped = min(1.0, max(0.08, ratio))
            let fillWidth = geo.size.width * clamped

            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.white.opacity(0.10))
                    .overlay {
                        Capsule()
                            .strokeBorder(Color.white.opacity(0.18), lineWidth: 0.8)
                    }

                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [startColor, endColor],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: fillWidth)
                    .overlay {
                        // Subtle glass segment dividers matching the reference bar.
                        HStack(spacing: 0) {
                            ForEach(0..<4, id: \.self) { idx in
                                Spacer()
                                if idx < 3 {
                                    Rectangle()
                                        .fill(Color.white.opacity(0.18))
                                        .frame(width: 1, height: 14)
                                }
                            }
                            Spacer()
                        }
                    }
                    .overlay {
                        Capsule()
                            .strokeBorder(Color.white.opacity(0.45), lineWidth: 0.8)
                    }
                    .shadow(color: endColor.opacity(0.45), radius: 8, y: 0)
            }
        }
        .frame(height: 22)
    }
}
