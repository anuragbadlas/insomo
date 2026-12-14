import SwiftUI

struct ContentView: View {
    @EnvironmentObject var store: SleepDataStore
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                HomeView()
            }
            .tabItem {
                Label("Home", systemImage: "moon.stars.fill")
            }
            .tag(0)

            NavigationStack {
                CalmSoundsView()
            }
            .tabItem {
                Label("Sounds", systemImage: "waveform.path")
            }
            .tag(1)

            NavigationStack {
                ResearchView()
            }
            .tabItem {
                Label("Research", systemImage: "book.fill")
            }
            .tag(2)

            NavigationStack {
                ProfileView()
            }
            .tabItem {
                Label("Settings", systemImage: "gearshape.fill")
            }
            .tag(3)
        }
        .tint(InsomoTheme.accent)
    }
}
