import SwiftUI

struct SleepEntryFormView: View {
    @EnvironmentObject var store: SleepDataStore
    @Environment(\.dismiss) private var dismiss

    @State private var date = Date()
    @State private var bedtime = Calendar.current.date(from: DateComponents(hour: 22, minute: 0)) ?? Date()
    @State private var wakeUpTime = Calendar.current.date(from: DateComponents(hour: 6, minute: 0)) ?? Date()
    @State private var sleepLatency = 15
    @State private var nightAwakenings = 0
    @State private var freshnessRating = 3
    @State private var fatigueRating = 2

    private var estimatedDuration: Double {
        var interval = wakeUpTime.timeIntervalSince(bedtime)
        if interval < 0 { interval += 24 * 3600 }
        return interval / 3600.0
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 28) {
                    VStack(spacing: 10) {
                        Image(systemName: "moon.zzz.fill")
                            .font(.system(size: 36, weight: .light))
                            .foregroundStyle(InsomoTheme.accentGradient)

                        Text(formatDuration(estimatedDuration))
                            .font(.system(size: 42, weight: .bold, design: .rounded))
                            .foregroundStyle(InsomoTheme.durationColor(estimatedDuration))

                        Text("estimated sleep")
                            .font(.system(size: 13, design: .rounded))
                            .foregroundStyle(InsomoTheme.textMuted)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 24)

                    // Date picker
                    HStack {
                        HStack(spacing: 10) {
                            Image(systemName: "calendar")
                                .foregroundStyle(InsomoTheme.golden)
                            Text("Date")
                                .font(.subheadline)
                                .foregroundStyle(InsomoTheme.textSecondary)
                        }
                        Spacer()
                        DatePicker("", selection: $date, in: ...Date(), displayedComponents: .date)
                            .labelsHidden()
                            .tint(InsomoTheme.accent)
                    }
                    .softCard()
                    .padding(.horizontal, 24)

                    VStack(spacing: 20) {
                        timeRow(icon: "moon.fill", label: "Bedtime", selection: $bedtime)
                        Divider().overlay(Color.white.opacity(0.05))
                        timeRow(icon: "sunrise.fill", label: "Wake up", selection: $wakeUpTime)
                    }
                    .softCard()
                    .padding(.horizontal, 24)

                    VStack(spacing: 20) {
                        HStack {
                            Label("Fell asleep in", systemImage: "timer")
                                .font(.subheadline)
                                .foregroundStyle(InsomoTheme.textSecondary)
                            Spacer()
                            Stepper("\(sleepLatency) min", value: $sleepLatency, in: 0...120, step: 5)
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(InsomoTheme.textPrimary)
                        }

                        Divider().overlay(Color.white.opacity(0.05))

                        HStack {
                            Label("Woke up at night", systemImage: "moon.fill")
                                .font(.subheadline)
                                .foregroundStyle(InsomoTheme.textSecondary)
                            Spacer()
                            Stepper("\(nightAwakenings)×", value: $nightAwakenings, in: 0...10)
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(InsomoTheme.textPrimary)
                        }
                    }
                    .softCard()
                    .padding(.horizontal, 24)

                    VStack(spacing: 20) {
                        StarRatingView(rating: $freshnessRating, label: "How fresh did you feel?")
                        Divider().overlay(Color.white.opacity(0.05))
                        StarRatingView(rating: $fatigueRating, label: "Daytime tiredness?")
                    }
                    .softCard()
                    .padding(.horizontal, 24)

                    Button {
                        let entry = SleepEntry(
                            date: date,
                            bedtime: bedtime,
                            wakeUpTime: wakeUpTime,
                            sleepLatencyMinutes: sleepLatency,
                            nightAwakenings: nightAwakenings,
                            freshnessRating: freshnessRating,
                            fatigueRating: fatigueRating
                        )
                        store.addEntry(entry)
                        dismiss()
                    } label: {
                        Text("Save")
                            .font(.system(size: 17, weight: .semibold, design: .rounded))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .background(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(InsomoTheme.accentGradient)
                                    .shadow(color: InsomoTheme.accent.opacity(0.2), radius: 12, y: 4)
                            )
                    }
                    .padding(.horizontal, 24)
                }
                .padding(.vertical, 12)
            }
            .background(InsomoTheme.background.ignoresSafeArea())
            .navigationTitle("Log Sleep")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(InsomoTheme.textSecondary)
                }
            }
        }
    }

    private func timeRow(icon: String, label: String, selection: Binding<Date>) -> some View {
        HStack {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .foregroundStyle(InsomoTheme.accent)
                Text(label)
                    .font(.subheadline)
                    .foregroundStyle(InsomoTheme.textSecondary)
            }
            Spacer()
            DatePicker("", selection: selection, displayedComponents: .hourAndMinute)
                .labelsHidden()
                .tint(InsomoTheme.accent)
        }
    }
}
