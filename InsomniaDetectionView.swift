import SwiftUI

struct InsomniaDetectionView: View {
    @EnvironmentObject var store: SleepDataStore
    @State private var isAnalyzing = false
    @State private var showResult = false
    @State private var animatedProgress: Double = 0

    // Use today's entry or latest entry for detection
    private var entry: SleepEntry? {
        store.todayEntry ?? store.entries.sorted(by: { $0.date > $1.date }).first
    }

    // MARK: - Scoring System

    private func durationScore(_ hours: Double) -> Int {
        switch hours {
        case 7...: return 0
        case 6..<7: return 1
        case 5..<6: return 2
        default: return 3
        }
    }

    private func latencyScore(_ minutes: Int) -> Int {
        switch minutes {
        case 0...20: return 0
        case 21...40: return 1
        case 41...60: return 2
        default: return 3
        }
    }

    private func awakeningsScore(_ count: Int) -> Int {
        switch count {
        case 0...1: return 0
        case 2: return 1
        case 3: return 2
        default: return 3
        }
    }

    private func fatigueScore(_ rating: Int) -> Int {
        switch rating {
        case 1...2: return 0
        case 3: return 1
        case 4: return 2
        default: return 3
        }
    }

    private var totalScore: Int {
        guard let e = entry else { return 0 }
        let a = durationScore(e.sleepDuration)
        let b = latencyScore(e.sleepLatencyMinutes)
        let c = awakeningsScore(e.nightAwakenings)
        let d = fatigueScore(e.fatigueRating)
        return a + b + c + d
    }

    private var insomniaPercentage: Double {
        (Double(totalScore) / 12.0) * 100.0
    }

    private var severityLevel: String {
        switch insomniaPercentage {
        case 0...30: return "healthy"
        case 31...60: return "moderate"
        default: return "severe"
        }
    }

    private var severityColor: Color {
        switch severityLevel {
        case "healthy": return InsomoTheme.mint
        case "moderate": return InsomoTheme.golden
        default: return InsomoTheme.rose
        }
    }

    private var severityTitle: String {
        switch severityLevel {
        case "healthy": return "Healthy Sleep"
        case "moderate": return "Mild / Moderate Insomnia"
        default: return "Severe Insomnia Risk"
        }
    }

    private var suggestionText: String {
        switch severityLevel {
        case "healthy":
            return """
            Your sleep pattern looks healthy and stable.
            You're getting enough rest each night.
            Keep maintaining your current bedtime routine.
            Stay consistent with your sleep and wake times.
            Avoid caffeine later in the day to preserve quality.
            Light exercise during the day supports deep sleep.
            Keep screens off at least 30 minutes before bed.
            Great job — your habits are working well!
            """
        case "moderate":
            return """
            Your sleep shows signs of mild to moderate disruption.
            Consider establishing a fixed bedtime every night.
            Reduce screen time at least one hour before sleep.
            Try relaxation techniques like deep breathing or meditation.
            Avoid heavy meals and caffeine close to bedtime.
            Create a dark, cool, and quiet sleep environment.
            Limit daytime naps to 20 minutes or less.
            Small improvements in routine can make a big difference.
            """
        default:
            return """
            Your results indicate a high risk of insomnia.
            Persistent poor sleep can affect your overall health.
            It's important to establish a strict sleep schedule.
            Avoid all stimulants after early afternoon hours.
            Practice calming activities like yoga or journaling.
            Make your bedroom exclusively for rest and sleep.
            Consider speaking with a healthcare professional.
            Early intervention leads to better long-term outcomes.
            """
        }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 28) {
                if !showResult {
                    // Pre-analysis state
                    preAnalysisView
                } else {
                    // Result state
                    resultView
                }
            }
            .padding(.vertical, 20)
        }
        .background(InsomoTheme.background.ignoresSafeArea())
        .navigationTitle("Insomnia Detection")
        .navigationBarTitleDisplayMode(.large)
    }

    // MARK: - Pre-Analysis View

    private var preAnalysisView: some View {
        VStack(spacing: 32) {
            // Icon
            VStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(InsomoTheme.accent.opacity(0.08))
                        .frame(width: 120, height: 120)
                        .blur(radius: 20)

                    Image(systemName: "brain.head.profile.fill")
                        .font(.system(size: 50, weight: .light))
                        .foregroundStyle(InsomoTheme.accentGradient)
                        .symbolEffect(.pulse, isActive: isAnalyzing)
                }

                Text(isAnalyzing ? "Analyzing your sleep…" : "Insomnia Detection")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundStyle(InsomoTheme.textPrimary)

                Text("Uses your latest sleep data to calculate your insomnia risk level")
                    .font(.system(size: 14, design: .rounded))
                    .foregroundStyle(InsomoTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 280)
            }
            .padding(.top, 20)

            // Data preview
            if let e = entry {
                VStack(spacing: 14) {
                    Text("Data Being Analyzed")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(InsomoTheme.textMuted)
                        .textCase(.uppercase)
                        .tracking(0.5)

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        dataChip(icon: "bed.double.fill", label: "Duration", value: formatDuration(e.sleepDuration), color: InsomoTheme.accent)
                        dataChip(icon: "clock.fill", label: "Sleep Latency", value: "\(e.sleepLatencyMinutes) min", color: InsomoTheme.accentSoft)
                        dataChip(icon: "moon.zzz.fill", label: "Awakenings", value: "\(e.nightAwakenings)", color: InsomoTheme.peach)
                        dataChip(icon: "bolt.fill", label: "Fatigue", value: "\(e.fatigueRating)/5", color: InsomoTheme.rose)
                    }
                }
                .softCard()
                .padding(.horizontal, 24)
            }

            // Analyze button
            if !isAnalyzing {
                Button {
                    guard entry != nil else { return }
                    withAnimation(.spring(response: 0.4)) {
                        isAnalyzing = true
                    }
                    // Simulate analysis delay
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                            isAnalyzing = false
                            showResult = true
                        }
                        // Animate the progress ring
                        withAnimation(.easeOut(duration: 1.2)) {
                            animatedProgress = insomniaPercentage
                        }
                    }
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "waveform.path.ecg")
                            .font(.system(size: 16))
                        Text("Analyze Now")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(InsomoTheme.accentGradient)
                            .shadow(color: InsomoTheme.accent.opacity(0.3), radius: 16, y: 6)
                    )
                }
                .padding(.horizontal, 24)
                .opacity(entry == nil ? 0.4 : 1)
                .disabled(entry == nil)

                if entry == nil {
                    Text("Log a sleep entry first to run detection.")
                        .font(.system(size: 13, design: .rounded))
                        .foregroundStyle(InsomoTheme.textMuted)
                }
            } else {
                // Loading indicator
                ProgressView()
                    .progressViewStyle(.circular)
                    .tint(InsomoTheme.accent)
                    .scaleEffect(1.3)
                    .padding(.top, 10)
            }
        }
    }

    // MARK: - Result View

    private var resultView: some View {
        VStack(spacing: 24) {
            // Percentage Ring
            ZStack {
                Circle()
                    .stroke(severityColor.opacity(0.12), lineWidth: 14)
                    .frame(width: 160, height: 160)

                Circle()
                    .trim(from: 0, to: animatedProgress / 100.0)
                    .stroke(severityColor, style: StrokeStyle(lineWidth: 14, lineCap: .round))
                    .frame(width: 160, height: 160)
                    .rotationEffect(.degrees(-90))

                VStack(spacing: 4) {
                    Text("\(Int(animatedProgress))%")
                        .font(.system(size: 40, weight: .bold, design: .rounded))
                        .foregroundStyle(severityColor)
                    Text("Insomnia")
                        .font(.system(size: 12, design: .rounded))
                        .foregroundStyle(InsomoTheme.textMuted)
                }
            }
            .padding(.top, 16)

            // Severity Badge
            Text(severityTitle)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(severityColor)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(
                    Capsule()
                        .fill(severityColor.opacity(0.12))
                )

            // Score breakdown
            VStack(alignment: .leading, spacing: 14) {
                Text("Score Breakdown")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundStyle(InsomoTheme.textPrimary)

                if let e = entry {
                    scoreRow(label: "Sleep Duration", raw: formatDuration(e.sleepDuration), score: durationScore(e.sleepDuration))
                    scoreRow(label: "Sleep Latency", raw: "\(e.sleepLatencyMinutes) min", score: latencyScore(e.sleepLatencyMinutes))
                    scoreRow(label: "Night Awakenings", raw: "\(e.nightAwakenings)", score: awakeningsScore(e.nightAwakenings))
                    scoreRow(label: "Daytime Fatigue", raw: "\(e.fatigueRating)/5", score: fatigueScore(e.fatigueRating))

                    Divider().overlay(Color.white.opacity(0.06))

                    HStack {
                        Text("Total Score")
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundStyle(InsomoTheme.textPrimary)
                        Spacer()
                        Text("\(totalScore) / 12")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundStyle(severityColor)
                    }
                }
            }
            .softCard()
            .padding(.horizontal, 24)

            // Suggestion
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) {
                    Image(systemName: "lightbulb.fill")
                        .font(.system(size: 15))
                        .foregroundStyle(InsomoTheme.golden)
                    Text("Recommendation")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundStyle(InsomoTheme.textPrimary)
                }

                Text(suggestionText)
                    .font(.system(size: 13, design: .rounded))
                    .foregroundStyle(InsomoTheme.textSecondary)
                    .lineSpacing(5)
            }
            .softCard()
            .padding(.horizontal, 24)

            // Re-test button
            Button {
                withAnimation(.spring(response: 0.4)) {
                    showResult = false
                    animatedProgress = 0
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.system(size: 14))
                    Text("Test Again")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                }
                .foregroundStyle(InsomoTheme.accent)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(InsomoTheme.accent.opacity(0.08))
                )
            }
            .padding(.horizontal, 24)
        }
    }

    // MARK: - Helpers

    private func dataChip(icon: String, label: String, value: String, color: Color) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundStyle(color)
            Text(value)
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundStyle(InsomoTheme.textPrimary)
            Text(label)
                .font(.system(size: 11, design: .rounded))
                .foregroundStyle(InsomoTheme.textMuted)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(color.opacity(0.06))
        )
    }

    private func scoreRow(label: String, raw: String, score: Int) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 13, design: .rounded))
                .foregroundStyle(InsomoTheme.textSecondary)
            Spacer()
            Text(raw)
                .font(.system(size: 13, design: .rounded))
                .foregroundStyle(InsomoTheme.textMuted)
                .frame(width: 60, alignment: .trailing)
            HStack(spacing: 3) {
                ForEach(0..<3, id: \.self) { i in
                    Circle()
                        .fill(i < score ? severityColor : Color.white.opacity(0.08))
                        .frame(width: 8, height: 8)
                }
            }
            .frame(width: 36, alignment: .trailing)
        }
    }
}
