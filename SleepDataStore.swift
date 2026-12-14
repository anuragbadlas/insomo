import Foundation
import SwiftUI
import Combine

// MARK: - Sleep Data Store

class SleepDataStore: ObservableObject {
    @Published var entries: [SleepEntry] = []
    @Published var settings: UserSettings = UserSettings()

    init() {
        loadEntries()
        loadSettings()
    }

    // MARK: - Persistence

    func save() {
        if let data = try? JSONEncoder().encode(entries) {
            UserDefaults.standard.set(data, forKey: "insomo_entries")
        }
        if let data = try? JSONEncoder().encode(settings) {
            UserDefaults.standard.set(data, forKey: "insomo_settings")
        }
    }

    private func loadEntries() {
        guard let data = UserDefaults.standard.data(forKey: "insomo_entries"),
              let decoded = try? JSONDecoder().decode([SleepEntry].self, from: data) else { return }
        entries = decoded
    }

    private func loadSettings() {
        guard let data = UserDefaults.standard.data(forKey: "insomo_settings"),
              let decoded = try? JSONDecoder().decode(UserSettings.self, from: data) else { return }
        settings = decoded
    }

    // MARK: - CRUD

    func addEntry(_ entry: SleepEntry) {
        entries.append(entry)
        save()
    }

    func deleteEntry(_ entry: SleepEntry) {
        entries.removeAll { $0.id == entry.id }
        save()
    }

    // MARK: - Analytics

    var sortedEntries: [SleepEntry] {
        entries.sorted { $0.date > $1.date }
    }

    var last7DaysEntries: [SleepEntry] {
        let cutoff = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        return entries.filter { $0.date >= cutoff }.sorted { $0.date < $1.date }
    }

    var last30DaysEntries: [SleepEntry] {
        let cutoff = Calendar.current.date(byAdding: .day, value: -30, to: Date()) ?? Date()
        return entries.filter { $0.date >= cutoff }.sorted { $0.date < $1.date }
    }

    var weeklyAverageSleep: Double {
        let recent = last7DaysEntries
        guard !recent.isEmpty else { return 0 }
        return recent.reduce(0) { $0 + $1.sleepDuration } / Double(recent.count)
    }

    var monthlyAverageSleep: Double {
        let recent = last30DaysEntries
        guard !recent.isEmpty else { return 0 }
        return recent.reduce(0) { $0 + $1.sleepDuration } / Double(recent.count)
    }

    var weeklyAverageScore: Double {
        let recent = last7DaysEntries
        guard !recent.isEmpty else { return 0 }
        return recent.reduce(0) { $0 + $1.sleepScore } / Double(recent.count)
    }

    var percentOptimalNightsWeekly: Double {
        let recent = last7DaysEntries
        guard !recent.isEmpty else { return 0 }
        let optimal = recent.filter { $0.sleepDuration >= 7 }.count
        return Double(optimal) / Double(recent.count) * 100
    }

    var percentOptimalNightsMonthly: Double {
        let recent = last30DaysEntries
        guard !recent.isEmpty else { return 0 }
        let optimal = recent.filter { $0.sleepDuration >= 7 }.count
        return Double(optimal) / Double(recent.count) * 100
    }

    var monthlyAverageScore: Double {
        let recent = last30DaysEntries
        guard !recent.isEmpty else { return 0 }
        return recent.reduce(0) { $0 + $1.sleepScore } / Double(recent.count)
    }

    var averageFreshnessMonthly: Double {
        let recent = last30DaysEntries
        guard !recent.isEmpty else { return 0 }
        return Double(recent.reduce(0) { $0 + $1.freshnessRating }) / Double(recent.count)
    }

    var monthlyStabilityScore: String {
        let recent = last30DaysEntries
        guard recent.count >= 3 else { return "—" }
        let bedtimeMinutes = recent.map { entry -> Int in
            let comps = Calendar.current.dateComponents([.hour, .minute], from: entry.bedtime)
            var mins = (comps.hour ?? 0) * 60 + (comps.minute ?? 0)
            if mins < 720 { mins += 1440 }
            return mins
        }
        let avg = bedtimeMinutes.reduce(0, +) / bedtimeMinutes.count
        let maxDev = bedtimeMinutes.map { abs($0 - avg) }.max() ?? 0
        if maxDev <= 30 { return "Stable" }
        else if maxDev <= 60 { return "Moderate" }
        else { return "Unstable" }
    }

    var monthlyTrendComparison: String? {
        let twoMonthsAgo = Calendar.current.date(byAdding: .day, value: -60, to: Date()) ?? Date()
        let oneMonthAgo = Calendar.current.date(byAdding: .day, value: -30, to: Date()) ?? Date()

        let prevMonth = entries.filter { $0.date >= twoMonthsAgo && $0.date < oneMonthAgo }
        let currMonth = last30DaysEntries

        guard !prevMonth.isEmpty, !currMonth.isEmpty else { return nil }

        let prevAvg = prevMonth.reduce(0) { $0 + $1.sleepScore } / Double(prevMonth.count)
        let currAvg = currMonth.reduce(0) { $0 + $1.sleepScore } / Double(currMonth.count)
        let diff = currAvg - prevAvg

        if diff >= 10 { return "Improved" }
        else if diff <= -10 { return "Declined" }
        return "Stable"
    }

    var averageFreshnessWeekly: Double {
        let recent = last7DaysEntries
        guard !recent.isEmpty else { return 0 }
        return Double(recent.reduce(0) { $0 + $1.freshnessRating }) / Double(recent.count)
    }

    // MARK: - Consistency

    var bedtimeConsistency: String {
        let recent = last7DaysEntries
        guard recent.count >= 2 else { return "—" }
        let bedtimeMinutes = recent.map { entry -> Int in
            let comps = Calendar.current.dateComponents([.hour, .minute], from: entry.bedtime)
            var mins = (comps.hour ?? 0) * 60 + (comps.minute ?? 0)
            if mins < 720 { mins += 1440 }
            return mins
        }
        let avg = bedtimeMinutes.reduce(0, +) / bedtimeMinutes.count
        let maxDev = bedtimeMinutes.map { abs($0 - avg) }.max() ?? 0
        if maxDev <= 30 { return "Consistent" }
        else if maxDev <= 60 { return "Mild" }
        else { return "Irregular" }
    }

    // MARK: - Pattern Detection

    var sleepAlert: String? {
        let recent = last7DaysEntries
        guard recent.count >= 4 else { return nil }

        let poorDays = recent.filter { $0.sleepScore < 65 }.count
        if poorDays >= 4 {
            return "Repeated poor sleep pattern detected over the past week."
        }

        let shortSleep = recent.filter { $0.sleepDuration < 6 }.count
        if shortSleep >= 4 {
            return "Insufficient sleep (<6h) on \(shortSleep) of the last 7 days."
        }

        return nil
    }

    var weeklyTrend: String? {
        let twoWeeksAgo = Calendar.current.date(byAdding: .day, value: -14, to: Date()) ?? Date()
        let oneWeekAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()

        let prevWeek = entries.filter { $0.date >= twoWeeksAgo && $0.date < oneWeekAgo }
        let currWeek = last7DaysEntries

        guard !prevWeek.isEmpty, !currWeek.isEmpty else { return nil }

        let prevAvg = prevWeek.reduce(0) { $0 + $1.sleepScore } / Double(prevWeek.count)
        let currAvg = currWeek.reduce(0) { $0 + $1.sleepScore } / Double(currWeek.count)
        let diff = currAvg - prevAvg

        if diff >= 10 { return "Sleep improving consistently!" }
        else if diff <= -10 { return "Sleep stability declining." }
        return nil
    }

    var todayEntry: SleepEntry? {
        let today = Calendar.current.startOfDay(for: Date())
        return entries.first { Calendar.current.isDate($0.date, inSameDayAs: today) }
    }

    var latestScore: Double {
        sortedEntries.first?.sleepScore ?? 0
    }

    var latestSeverity: InsomniaSeverity {
        InsomniaSeverity.from(score: latestScore)
    }
}
