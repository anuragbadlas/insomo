import SwiftUI
import Charts

struct TrackView: View {
    @EnvironmentObject var store: SleepDataStore
    @State private var showSleepEntry = false
    @State private var period = 0

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 28) {
                if store.entries.isEmpty {
                    EmptyStateView(
                        icon: "moon.zzz.fill",
                        title: "No Sleep Data Yet",
                        message: "Log your first night's sleep to see your patterns and score here."
                    )
                } else {
                    // Daily Score Card
                    dailyScoreCard
                        .padding(.horizontal, 24)

                    // Insomnia Detection Button
                    NavigationLink {
                        InsomniaDetectionView()
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "brain.head.profile.fill")
                                .font(.system(size: 18))
                            Text("Insomnia Detection")
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(InsomoTheme.textMuted)
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [InsomoTheme.rose.opacity(0.8), InsomoTheme.accent.opacity(0.8)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .shadow(color: InsomoTheme.rose.opacity(0.2), radius: 12, y: 4)
                        )
                    }
                    .padding(.horizontal, 24)

                    Picker("Period", selection: $period) {
                        Text("7 Days").tag(0)
                        Text("30 Days").tag(1)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal, 24)

                    scoreOverview
                        .padding(.horizontal, 24)

                    durationChart
                        .padding(.horizontal, 24)

                    scoreTrend
                        .padding(.horizontal, 24)

                    // Monthly Analytics (only in 30-day mode)
                    if period == 1 {
                        monthlyAnalytics
                            .padding(.horizontal, 24)
                    }

                    alertCard
                        .padding(.horizontal, 24)

                    // Severity Legend
                    severityLegend
                        .padding(.horizontal, 24)
                }
            }
            .padding(.vertical, 20)
        }
        .background(InsomoTheme.background.ignoresSafeArea())
        .navigationTitle("Sleep Tracking")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { showSleepEntry = true } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(InsomoTheme.accent)
                }
            }
        }
        .sheet(isPresented: $showSleepEntry) {
            SleepEntryFormView()
                .environmentObject(store)
        }
    }

    private var scoreOverview: some View {
        HStack(spacing: 0) {
            VStack(spacing: 8) {
                CircularProgress(
                    progress: store.latestScore / 100.0,
                    label: "score",
                    color: InsomoTheme.severityColor(store.latestSeverity),
                    size: 110
                )
                ScoreBadge(severity: store.latestSeverity)
            }
            .frame(maxWidth: .infinity)

            VStack(alignment: .leading, spacing: 18) {
                miniStat(
                    label: "Avg Sleep",
                    value: formatDuration(period == 0 ? store.weeklyAverageSleep : store.monthlyAverageSleep),
                    color: InsomoTheme.accentSoft
                )
                miniStat(
                    label: "Optimal",
                    value: "\(Int(period == 0 ? store.percentOptimalNightsWeekly : store.percentOptimalNightsMonthly))%",
                    color: InsomoTheme.mint
                )
                miniStat(
                    label: "Consistency",
                    value: store.bedtimeConsistency,
                    color: InsomoTheme.peach
                )
            }
            .frame(maxWidth: .infinity)
        }
        .softCard()
    }

    private func miniStat(label: String, value: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label)
                .font(.caption2)
                .foregroundStyle(InsomoTheme.textMuted)
            Text(value)
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundStyle(color)
        }
    }

    private var durationChart: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Sleep Duration")
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundStyle(InsomoTheme.textPrimary)

            let entries = period == 0 ? store.last7DaysEntries : store.last30DaysEntries

            if entries.isEmpty {
                Text("No data for this period")
                    .font(.subheadline)
                    .foregroundStyle(InsomoTheme.textMuted)
                    .frame(height: 160)
                    .frame(maxWidth: .infinity)
            } else {
                Chart(entries) { entry in
                    BarMark(
                        x: .value("Date", entry.date, unit: .day),
                        y: .value("Hours", entry.sleepDuration)
                    )
                    .foregroundStyle(InsomoTheme.durationColor(entry.sleepDuration).gradient)
                    .cornerRadius(6)
                }
                .chartYAxis {
                    AxisMarks { _ in
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.3))
                            .foregroundStyle(Color.white.opacity(0.06))
                        AxisValueLabel()
                            .foregroundStyle(InsomoTheme.textMuted)
                    }
                }
                .chartXAxis {
                    AxisMarks(values: .stride(by: .day)) { _ in
                        AxisValueLabel(format: .dateTime.weekday(.narrow))
                            .foregroundStyle(InsomoTheme.textMuted)
                    }
                }
                .frame(height: 160)
            }
        }
        .softCard()
    }

    private var scoreTrend: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Score Trend")
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundStyle(InsomoTheme.textPrimary)

            let entries = period == 0 ? store.last7DaysEntries : store.last30DaysEntries

            if entries.isEmpty {
                Text("No data for this period")
                    .font(.subheadline)
                    .foregroundStyle(InsomoTheme.textMuted)
                    .frame(height: 140)
                    .frame(maxWidth: .infinity)
            } else {
                Chart(entries) { entry in
                    AreaMark(
                        x: .value("Date", entry.date, unit: .day),
                        y: .value("Score", entry.sleepScore)
                    )
                    .foregroundStyle(
                        LinearGradient(
                            colors: [InsomoTheme.accent.opacity(0.25), .clear],
                            startPoint: .top, endPoint: .bottom
                        )
                    )
                    .interpolationMethod(.catmullRom)

                    LineMark(
                        x: .value("Date", entry.date, unit: .day),
                        y: .value("Score", entry.sleepScore)
                    )
                    .foregroundStyle(InsomoTheme.accent)
                    .interpolationMethod(.catmullRom)
                    .lineStyle(StrokeStyle(lineWidth: 2.5))
                }
                .chartYScale(domain: 0...100)
                .chartYAxis {
                    AxisMarks(values: [0, 50, 100]) { _ in
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.3))
                            .foregroundStyle(Color.white.opacity(0.06))
                        AxisValueLabel()
                            .foregroundStyle(InsomoTheme.textMuted)
                    }
                }
                .chartXAxis {
                    AxisMarks(values: .stride(by: .day)) { _ in
                        AxisValueLabel(format: .dateTime.weekday(.narrow))
                            .foregroundStyle(InsomoTheme.textMuted)
                    }
                }
                .frame(height: 140)
            }
        }
        .softCard()
    }

    // MARK: - Daily Score Card

    private var dailyScoreCard: some View {
        Group {
            if let entry = store.todayEntry {
                VStack(spacing: 16) {
                    Text("Today's Sleep")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundStyle(InsomoTheme.textMuted)

                    HStack(spacing: 24) {
                        VStack(spacing: 6) {
                            Text("\(Int(entry.sleepScore))")
                                .font(.system(size: 44, weight: .bold, design: .rounded))
                                .foregroundStyle(InsomoTheme.severityColor(entry.severity))
                            Text("sleep score")
                                .font(.system(size: 12, design: .rounded))
                                .foregroundStyle(InsomoTheme.textMuted)
                        }

                        VStack(alignment: .leading, spacing: 10) {
                            HStack(spacing: 8) {
                                Image(systemName: "bed.double.fill")
                                    .font(.system(size: 12))
                                    .foregroundStyle(InsomoTheme.accentSoft)
                                Text(formatDuration(entry.sleepDuration))
                                    .font(.system(size: 14, weight: .medium, design: .rounded))
                                    .foregroundStyle(InsomoTheme.textPrimary)
                            }
                            HStack(spacing: 8) {
                                Image(systemName: "sparkles")
                                    .font(.system(size: 12))
                                    .foregroundStyle(InsomoTheme.golden)
                                Text("Freshness \(entry.freshnessRating)/5")
                                    .font(.system(size: 14, weight: .medium, design: .rounded))
                                    .foregroundStyle(InsomoTheme.textPrimary)
                            }
                            HStack(spacing: 8) {
                                Image(systemName: entry.severity.emoji == "😴" ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                                    .font(.system(size: 12))
                                    .foregroundStyle(InsomoTheme.severityColor(entry.severity))
                                Text(entry.durationLabel)
                                    .font(.system(size: 14, weight: .medium, design: .rounded))
                                    .foregroundStyle(InsomoTheme.textPrimary)
                            }
                        }
                    }

                    ScoreBadge(severity: entry.severity)
                }
                .frame(maxWidth: .infinity)
                .softCard()
            }
        }
    }

    // MARK: - Monthly Analytics

    private var monthlyAnalytics: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Monthly Summary")
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundStyle(InsomoTheme.textPrimary)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                monthlyStat(
                    label: "Avg Duration",
                    value: formatDuration(store.monthlyAverageSleep),
                    icon: "bed.double.fill",
                    color: InsomoTheme.accentSoft
                )
                monthlyStat(
                    label: "Optimal Nights",
                    value: "\(Int(store.percentOptimalNightsMonthly))%",
                    icon: "checkmark.circle.fill",
                    color: InsomoTheme.mint
                )
                monthlyStat(
                    label: "Stability",
                    value: store.monthlyStabilityScore,
                    icon: "waveform.path.ecg",
                    color: InsomoTheme.peach
                )
                monthlyStat(
                    label: "Avg Score",
                    value: "\(Int(store.monthlyAverageScore))",
                    icon: "chart.bar.fill",
                    color: InsomoTheme.accent
                )
            }

            if let trend = store.monthlyTrendComparison {
                HStack(spacing: 10) {
                    Image(systemName: trend == "Improved" ? "arrow.up.right.circle.fill" :
                                      trend == "Declined" ? "arrow.down.right.circle.fill" :
                                      "equal.circle.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(trend == "Improved" ? InsomoTheme.mint :
                                         trend == "Declined" ? InsomoTheme.rose :
                                         InsomoTheme.golden)
                    Text("Month-over-month: \(trend)")
                        .font(.system(size: 13, design: .rounded))
                        .foregroundStyle(InsomoTheme.textSecondary)
                }
                .padding(.top, 4)
            }
        }
        .softCard()
    }

    private func monthlyStat(label: String, value: String, icon: String, color: Color) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundStyle(color)
            Text(value)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(InsomoTheme.textPrimary)
            Text(label)
                .font(.system(size: 11, design: .rounded))
                .foregroundStyle(InsomoTheme.textMuted)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(color.opacity(0.06))
        )
    }

    // MARK: - Severity Legend

    private var severityLegend: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Score Guide")
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundStyle(InsomoTheme.textPrimary)

            VStack(spacing: 10) {
                legendRow(range: "80–100", label: "Healthy", color: InsomoTheme.mint)
                legendRow(range: "65–79", label: "Mild Insomnia", color: InsomoTheme.golden)
                legendRow(range: "50–64", label: "Moderate Insomnia", color: InsomoTheme.peach)
                legendRow(range: "< 50", label: "Severe Insomnia", color: InsomoTheme.rose)
            }
        }
        .softCard()
    }

    private func legendRow(range: String, label: String, color: Color) -> some View {
        HStack(spacing: 12) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            Text(range)
                .font(.system(size: 13, weight: .semibold, design: .monospaced))
                .foregroundStyle(color)
                .frame(width: 60, alignment: .leading)
            Text(label)
                .font(.system(size: 13, design: .rounded))
                .foregroundStyle(InsomoTheme.textSecondary)
            Spacer()
        }
    }

    // MARK: - Alert Card

    private var alertCard: some View {
        Group {
            if let alert = store.sleepAlert {
                HStack(spacing: 14) {
                    Image(systemName: "exclamationmark.circle.fill")
                        .font(.title3)
                        .foregroundStyle(InsomoTheme.golden)
                    Text(alert)
                        .font(.subheadline)
                        .foregroundStyle(InsomoTheme.textSecondary)
                }
                .softCard()
            }

            if let trend = store.weeklyTrend {
                HStack(spacing: 14) {
                    Image(systemName: trend.contains("improving") ? "arrow.up.right" : "arrow.down.right")
                        .font(.title3)
                        .foregroundStyle(trend.contains("improving") ? InsomoTheme.mint : InsomoTheme.rose)
                    Text(trend)
                        .font(.subheadline)
                        .foregroundStyle(InsomoTheme.textSecondary)
                }
                .softCard()
            }
        }
    }
}
