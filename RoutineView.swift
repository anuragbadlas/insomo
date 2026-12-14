import SwiftUI

struct RoutineView: View {
    @EnvironmentObject var store: SleepDataStore

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 32) {
                // Header
                VStack(spacing: 10) {
                    Image(systemName: "clock.fill")
                        .font(.system(size: 40, weight: .light))
                        .foregroundStyle(InsomoTheme.accentGradient)

                    Text("Your Routine")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundStyle(InsomoTheme.textPrimary)

                    Text("Set your wake-up time and we'll plan the rest")
                        .font(.system(size: 14, design: .rounded))
                        .foregroundStyle(InsomoTheme.textSecondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 12)

                // Inputs
                VStack(spacing: 20) {
                    HStack {
                        HStack(spacing: 10) {
                            Image(systemName: "sunrise.fill")
                                .foregroundStyle(InsomoTheme.peach)
                            Text("Wake up at")
                                .font(.subheadline)
                                .foregroundStyle(InsomoTheme.textSecondary)
                        }
                        Spacer()
                        DatePicker("", selection: Binding(
                            get: { store.settings.wakeUpDate },
                            set: {
                                store.settings.wakeUpDate = $0
                                store.save()
                            }
                        ), displayedComponents: .hourAndMinute)
                        .labelsHidden()
                        .tint(InsomoTheme.accent)
                    }

                    Divider().overlay(Color.white.opacity(0.05))

                    HStack {
                        HStack(spacing: 10) {
                            Image(systemName: "bed.double.fill")
                                .foregroundStyle(InsomoTheme.accent)
                            Text("Sleep goal")
                                .font(.subheadline)
                                .foregroundStyle(InsomoTheme.textSecondary)
                        }
                        Spacer()
                        Stepper(
                            "\(String(format: "%.0f", store.settings.sleepGoalHours))h",
                            value: Binding(
                                get: { store.settings.sleepGoalHours },
                                set: {
                                    store.settings.sleepGoalHours = $0
                                    store.save()
                                }
                            ),
                            in: 6...10,
                            step: 0.5
                        )
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(InsomoTheme.textPrimary)
                    }
                }
                .softCard()
                .padding(.horizontal, 24)

                // Timeline
                VStack(spacing: 0) {
                    timelineItem(
                        icon: "cup.and.saucer.fill",
                        color: InsomoTheme.peach,
                        title: "Caffeine cut-off",
                        time: formatTime(store.settings.caffeineCutoff),
                        showLine: true
                    )

                    timelineItem(
                        icon: "brain.head.profile.fill",
                        color: InsomoTheme.rose,
                        title: "Start meditation",
                        time: formatTime(store.settings.meditationReminder),
                        showLine: true
                    )

                    timelineItem(
                        icon: "moon.fill",
                        color: InsomoTheme.accent,
                        title: "Bedtime",
                        time: formatTime(store.settings.idealBedtime),
                        showLine: true
                    )

                    timelineItem(
                        icon: "powersleep",
                        color: InsomoTheme.mint,
                        title: "Total Sleep Goal",
                        time: "\(String(format: "%.0f", store.settings.sleepGoalHours))h",
                        showLine: true
                    )

                    timelineItem(
                        icon: "sunrise.fill",
                        color: InsomoTheme.golden,
                        title: "Wake up",
                        time: formatTime(store.settings.wakeUpDate),
                        showLine: false
                    )
                }
                .softCard()
                .padding(.horizontal, 24)

                // Tips
                VStack(alignment: .leading, spacing: 16) {
                    Text("Sleep Tips")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundStyle(InsomoTheme.textPrimary)

                    tipItem(icon: "iphone.slash", text: "Screens off 1 hour before bed")
                    tipItem(icon: "lightbulb.min.fill", text: "Dim lights 30 minutes before sleeping")
                    tipItem(icon: "thermometer.medium", text: "Keep your room cool (18–20°C)")
                }
                .softCard()
                .padding(.horizontal, 24)
            }
            .padding(.bottom, 40)
        }
        .background(InsomoTheme.background.ignoresSafeArea())
        .navigationTitle("Routine")
        .navigationBarTitleDisplayMode(.large)
    }

    private func timelineItem(icon: String, color: Color, title: String, time: String, showLine: Bool) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.12))
                        .frame(width: 42, height: 42)

                    Image(systemName: icon)
                        .font(.system(size: 16))
                        .foregroundStyle(color)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundStyle(InsomoTheme.textSecondary)
                    Text(time)
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundStyle(color)
                }

                Spacer()
            }

            if showLine {
                HStack {
                    Rectangle()
                        .fill(color.opacity(0.12))
                        .frame(width: 2, height: 28)
                        .padding(.leading, 20)
                    Spacer()
                }
            }
        }
    }

    private func tipItem(icon: String, text: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundStyle(InsomoTheme.accent.opacity(0.7))
                .frame(width: 20)
            Text(text)
                .font(.system(size: 14, design: .rounded))
                .foregroundStyle(InsomoTheme.textSecondary)
        }
    }
}
