import SwiftUI

@main
struct MyApp: App {
    @StateObject private var store = SleepDataStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .preferredColorScheme(.dark)
        }
    }
}
