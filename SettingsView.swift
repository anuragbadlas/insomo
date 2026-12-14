import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var store: SleepDataStore
    @State private var showResetAlert = false

    private var streakDays: Int {
        var streak = 0
        let sorted = store.entries.sorted { $0.date > $1.date }
        let cal = Calendar.current
        var checkDate = cal.startOfDay(for: Date())
        for entry in sorted {
            if cal.isDate(entry.date, inSameDayAs: checkDate) {
                streak += 1
                checkDate = cal.date(byAdding: .day, value: -1, to: checkDate) ?? checkDate
            } else {
                break
            }
        }
        return streak
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 28) {
                // MARK: Profile Header
                VStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(InsomoTheme.accentGradient)
                            .frame(width: 90, height: 90)
                            .shadow(color: InsomoTheme.accent.opacity(0.3), radius: 20, y: 6)

                        Image(systemName: "moon.stars.fill")
                            .font(.system(size: 36, weight: .light))
                            .foregroundStyle(.white)
                    }

                    Text("Sleeper")
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .foregroundStyle(InsomoTheme.textPrimary)

                    Text("Tracking your journey to better sleep")
                        .font(.system(size: 14, design: .rounded))
                        .foregroundStyle(InsomoTheme.textSecondary)
                }
                .padding(.top, 8)

                // MARK: Stats Row
                HStack(spacing: 0) {
                    statPill(
                        value: "\(store.entries.count)",
                        label: "Nights",
                        color: InsomoTheme.accent
                    )
                    statDivider
                    statPill(
                        value: "\(streakDays)",
                        label: "Streak",
                        color: InsomoTheme.golden
                    )
                    statDivider
                    statPill(
                        value: store.entries.isEmpty ? "—" : "\(Int(store.weeklyAverageScore))",
                        label: "Avg Score",
                        color: InsomoTheme.mint
                    )
                }
                .softCard(padding: 20)
                .padding(.horizontal, 24)

                // MARK: Sleep Goal
                profileGroup(title: "My Sleep Goal") {
                    HStack {
                        HStack(spacing: 10) {
                            Image(systemName: "bed.double.fill")
                                .foregroundStyle(InsomoTheme.accent)
                                .frame(width: 22)
                            Text("Target")
                                .font(.system(size: 14, design: .rounded))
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
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundStyle(InsomoTheme.textPrimary)
                    }

                    Divider().overlay(Color.white.opacity(0.05))

                    HStack {
                        HStack(spacing: 10) {
                            Image(systemName: "sunrise.fill")
                                .foregroundStyle(InsomoTheme.peach)
                                .frame(width: 22)
                            Text("Wake-up")
                                .font(.system(size: 14, design: .rounded))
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
                }

                // MARK: Reminders
                profileGroup(title: "Reminders") {
                    reminderToggle(
                        icon: "cup.and.saucer.fill",
                        color: InsomoTheme.peach,
                        label: "Caffeine cut-off",
                        isOn: Binding(
                            get: { store.settings.caffeineReminderEnabled },
                            set: {
                                store.settings.caffeineReminderEnabled = $0
                                store.save()
                            }
                        )
                    )

                    Divider().overlay(Color.white.opacity(0.05))

                    reminderToggle(
                        icon: "brain.head.profile.fill",
                        color: InsomoTheme.rose,
                        label: "Meditation",
                        isOn: Binding(
                            get: { store.settings.meditationReminderEnabled },
                            set: {
                                store.settings.meditationReminderEnabled = $0
                                store.save()
                            }
                        )
                    )

                    Divider().overlay(Color.white.opacity(0.05))

                    reminderToggle(
                        icon: "bell.fill",
                        color: InsomoTheme.accentSoft,
                        label: "Notifications",
                        isOn: Binding(
                            get: { store.settings.notificationsEnabled },
                            set: {
                                store.settings.notificationsEnabled = $0
                                store.save()
                            }
                        )
                    )
                }

                // MARK: Theme Preferences
                profileGroup(title: "Theme") {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Accent Color")
                            .font(.system(size: 14, design: .rounded))
                            .foregroundStyle(InsomoTheme.textSecondary)

                        HStack(spacing: 16) {
                            ForEach(Array(themeColors.enumerated()), id: \.offset) { index, item in
                                Button {
                                    store.settings.selectedAccentIndex = index
                                    store.save()
                                } label: {
                                    ZStack {
                                        Circle()
                                            .fill(item.color)
                                            .frame(width: 36, height: 36)
                                            .shadow(color: item.color.opacity(0.4), radius: store.settings.selectedAccentIndex == index ? 8 : 0, y: 2)

                                        if store.settings.selectedAccentIndex == index {
                                            Circle()
                                                .stroke(.white, lineWidth: 2.5)
                                                .frame(width: 36, height: 36)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // MARK: About
                profileGroup(title: "About Insomo") {
                    aboutRow(icon: "info.circle", label: "Version", value: "1.0")
                    aboutRow(icon: "swift", label: "Built with", value: "SwiftUI")
                    aboutRow(icon: "trophy.fill", label: "For", value: "SSC 2025")
                }

                // MARK: Reset
                Button {
                    showResetAlert = true
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "trash")
                            .font(.system(size: 13))
                        Text("Clear All Data")
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                    }
                    .foregroundStyle(InsomoTheme.rose)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(InsomoTheme.rose.opacity(0.06))
                    )
                }
                .padding(.horizontal, 24)
                .alert("Clear all data?", isPresented: $showResetAlert) {
                    Button("Cancel", role: .cancel) {}
                    Button("Clear", role: .destructive) {
                        store.entries.removeAll()
                        store.save()
                    }
                } message: {
                    Text("This removes all logged sleep entries.")
                }
            }
            .padding(.bottom, 40)
        }
        .background(InsomoTheme.background.ignoresSafeArea())
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.large)
    }

    // MARK: - Helpers

    private func statPill(value: String, label: String, color: Color) -> some View {
        VStack(spacing: 6) {
            Text(value)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundStyle(color)
            Text(label)
                .font(.system(size: 11, design: .rounded))
                .foregroundStyle(InsomoTheme.textMuted)
        }
        .frame(maxWidth: .infinity)
    }

    private var statDivider: some View {
        Rectangle()
            .fill(Color.white.opacity(0.06))
            .frame(width: 1, height: 36)
    }

    @ViewBuilder
    private func profileGroup<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(InsomoTheme.textMuted)
                .textCase(.uppercase)
                .tracking(0.5)
                .padding(.leading, 4)

            VStack(spacing: 14) {
                content()
            }
            .softCard()
        }
        .padding(.horizontal, 24)
    }

    private func reminderToggle(icon: String, color: Color, label: String, isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .foregroundStyle(color)
                    .frame(width: 22)
                Text(label)
                    .font(.system(size: 14, design: .rounded))
                    .foregroundStyle(InsomoTheme.textSecondary)
            }
        }
        .tint(InsomoTheme.accent)
    }

    private func aboutRow(icon: String, label: String, value: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .foregroundStyle(InsomoTheme.accent.opacity(0.6))
                .frame(width: 22)
            Text(label)
                .font(.system(size: 14, design: .rounded))
                .foregroundStyle(InsomoTheme.textSecondary)
            Spacer()
            Text(value)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(InsomoTheme.textPrimary)
        }
    }
}
