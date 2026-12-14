import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: SleepDataStore
    @State private var showSleepEntry = false
    @State private var navigateToTrack = false
    @State private var navigateToRoutine = false

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good Morning"
        case 12..<17: return "Good Afternoon"
        case 17..<21: return "Good Evening"
        default: return "Good Night"
        }
    }

    private var randomQuote: String {
        sleepQuotes.randomElement() ?? sleepQuotes[0]
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                heroSection
                    .padding(.bottom, 36)

                quickActionButtons
                    .padding(.horizontal, 24)
                    .padding(.bottom, 32)

                if let entry = store.todayEntry {
                    todayCard(entry)
                        .padding(.horizontal, 24)
                        .padding(.bottom, 32)
                }

                exploreSection
                    .padding(.horizontal, 24)
                    .padding(.bottom, 40)
            }
        }
        .background(InsomoTheme.background.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showSleepEntry) {
            SleepEntryFormView()
                .environmentObject(store)
        }
        .navigationDestination(isPresented: $navigateToTrack) {
            TrackView()
        }
        .navigationDestination(isPresented: $navigateToRoutine) {
            RoutineView()
        }
    }

    private var heroSection: some View {
        VStack(spacing: 16) {
            Spacer().frame(height: 12)

            Image("Home_screen")
                .resizable()
                .scaledToFit()
                .frame(width: 240, height: 240)

            Text(randomQuote)
                .font(.system(size: 15, weight: .regular, design: .rounded))
                .foregroundStyle(InsomoTheme.textSecondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 280)
                .italic()

            Spacer().frame(height: 4)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(InsomoTheme.heroGradient.ignoresSafeArea(edges: .top))
    }

    private var quickActionButtons: some View {
        VStack(spacing: 12) {
            // Primary: Log Sleep
            Button {
                showSleepEntry = true
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "bed.double.fill")
                        .font(.system(size: 18))
                    Text("Log Tonight's Sleep")
                        .font(.system(size: 17, weight: .semibold, design: .rounded))
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(InsomoTheme.accentGradient)
                        .shadow(color: InsomoTheme.accent.opacity(0.25), radius: 16, y: 6)
                )
            }

            // Secondary: My Routine + Track Sleep
            HStack(spacing: 12) {
                Button {
                    navigateToRoutine = true
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "clock.fill")
                            .font(.system(size: 14))
                        Text("My Routine")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                    }
                    .foregroundStyle(InsomoTheme.accentSoft)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(InsomoTheme.accentSoft.opacity(0.08))
                    )
                }

                Button {
                    navigateToTrack = true
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "chart.line.uptrend.xyaxis")
                            .font(.system(size: 14))
                        Text("Track Sleep")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                    }
                    .foregroundStyle(InsomoTheme.mint)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(InsomoTheme.mint.opacity(0.08))
                    )
                }
            }
        }
    }

    private func todayCard(_ entry: SleepEntry) -> some View {
        HStack(spacing: 20) {
            VStack(spacing: 6) {
                Text(formatDuration(entry.sleepDuration))
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(InsomoTheme.durationColor(entry.sleepDuration))
                Text("slept")
                    .font(.caption)
                    .foregroundStyle(InsomoTheme.textMuted)
            }

            Divider()
                .frame(height: 40)
                .overlay(Color.white.opacity(0.08))

            VStack(spacing: 6) {
                Text("\(Int(entry.sleepScore))")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(InsomoTheme.severityColor(entry.severity))
                Text("score")
                    .font(.caption)
                    .foregroundStyle(InsomoTheme.textMuted)
            }

            Divider()
                .frame(height: 40)
                .overlay(Color.white.opacity(0.08))

            VStack(spacing: 6) {
                HStack(spacing: 2) {
                    ForEach(0..<entry.freshnessRating, id: \.self) { _ in
                        Image(systemName: "star.fill")
                            .font(.system(size: 10))
                            .foregroundStyle(InsomoTheme.golden)
                    }
                }
                Text("freshness")
                    .font(.caption)
                    .foregroundStyle(InsomoTheme.textMuted)
            }
        }
        .frame(maxWidth: .infinity)
        .softCard(padding: 24)
    }

    private var exploreSection: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Explore")
                .font(.system(size: 20, weight: .semibold, design: .rounded))
                .foregroundStyle(InsomoTheme.textPrimary)

            HStack(spacing: 14) {
                NavigationLink {
                    TrackView()
                } label: {
                    exploreCard(icon: "chart.line.uptrend.xyaxis", title: "Task Record", color: InsomoTheme.accent)
                }

                NavigationLink {
                    RoutineView()
                } label: {
                    exploreCard(icon: "clock.fill", title: "Routine", color: InsomoTheme.accentSoft)
                }
            }

            HStack(spacing: 14) {
                NavigationLink {
                    YogaView()
                } label: {
                    exploreCard(icon: "figure.yoga", title: "Yoga", color: InsomoTheme.peach)
                }

                NavigationLink {
                    HerbsView()
                } label: {
                    exploreCard(icon: "leaf.fill", title: "Herbs", color: InsomoTheme.mint)
                }
            }
        }
    }

    private func exploreCard(icon: String, title: String, color: Color) -> some View {
        VStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 26, weight: .light))
                .foregroundStyle(color)

            Text(title)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(InsomoTheme.textPrimary)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 100)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(InsomoTheme.surface.opacity(0.65))
                .shadow(color: .black.opacity(0.12), radius: 8, y: 3)
        )
    }
}
