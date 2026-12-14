import Foundation

// MARK: - Sleep Entry

struct SleepEntry: Codable, Identifiable {
    var id = UUID()
    var date: Date
    var bedtime: Date
    var wakeUpTime: Date
    var sleepLatencyMinutes: Int // minutes to fall asleep
    var nightAwakenings: Int
    var freshnessRating: Int    // 1-5
    var fatigueRating: Int      // 1-5

    var sleepDuration: Double {
        var interval = wakeUpTime.timeIntervalSince(bedtime)
        if interval < 0 { interval += 24 * 3600 } // handle overnight sleep
        return interval / 3600.0
    }

    // Weighted Sleep Score (0–100)
    var sleepScore: Double {
        // Duration (30%) — 8h = 100, 7h = 85, 6h = 60, 5h = 40, <5 = 20
        let durationScore: Double
        switch sleepDuration {
        case 8...: durationScore = 100
        case 7..<8: durationScore = 70 + (sleepDuration - 7) * 30
        case 6..<7: durationScore = 40 + (sleepDuration - 6) * 30
        case 5..<6: durationScore = 20 + (sleepDuration - 5) * 20
        default: durationScore = max(0, sleepDuration * 4)
        }

        // Latency (20%) — 0-15 min ideal
        let latencyScore: Double
        switch sleepLatencyMinutes {
        case 0...15: latencyScore = 100
        case 16...30: latencyScore = 70
        case 31...45: latencyScore = 50
        case 46...60: latencyScore = 30
        default: latencyScore = 10
        }

        // Awakenings (15%) — 0 ideal
        let awakeScore: Double
        switch nightAwakenings {
        case 0: awakeScore = 100
        case 1: awakeScore = 80
        case 2: awakeScore = 60
        case 3: awakeScore = 40
        default: awakeScore = 20
        }

        // Freshness (20%) — direct scale
        let freshScore = Double(freshnessRating) * 20.0

        // Fatigue inverted (15%) — lower fatigue = higher score
        let fatigueScore = Double(6 - fatigueRating) * 20.0

        return durationScore * 0.30
             + latencyScore * 0.20
             + awakeScore * 0.15
             + freshScore * 0.20
             + fatigueScore * 0.15
    }

    var severity: InsomniaSeverity {
        InsomniaSeverity.from(score: sleepScore)
    }

    var durationLabel: String {
        if sleepDuration >= 7 { return "Optimal" }
        else if sleepDuration >= 6 { return "Slightly Low" }
        else { return "Insufficient" }
    }
}

// MARK: - Insomnia Severity

enum InsomniaSeverity: String, Codable {
    case healthy = "Healthy"
    case mild = "Mild Insomnia"
    case moderate = "Moderate Insomnia"
    case severe = "Severe Insomnia"

    static func from(score: Double) -> InsomniaSeverity {
        switch score {
        case 80...100: return .healthy
        case 65..<80: return .mild
        case 50..<65: return .moderate
        default: return .severe
        }
    }

    var emoji: String {
        switch self {
        case .healthy: return "😴"
        case .mild: return "😐"
        case .moderate: return "😟"
        case .severe: return "😰"
        }
    }
}

// MARK: - User Settings

struct UserSettings: Codable {
    var sleepGoalHours: Double = 8.0
    var wakeUpHour: Int = 6
    var wakeUpMinute: Int = 0
    var caffeineReminderEnabled: Bool = true
    var meditationReminderEnabled: Bool = true
    var notificationsEnabled: Bool = true
    var selectedAccentIndex: Int = 0  // Theme preference

    var wakeUpDate: Date {
        get {
            Calendar.current.date(from: DateComponents(hour: wakeUpHour, minute: wakeUpMinute)) ?? Date()
        }
        set {
            let comps = Calendar.current.dateComponents([.hour, .minute], from: newValue)
            wakeUpHour = comps.hour ?? 6
            wakeUpMinute = comps.minute ?? 0
        }
    }

    var idealBedtime: Date {
        Calendar.current.date(byAdding: .second, value: -Int(sleepGoalHours * 3600), to: wakeUpDate) ?? wakeUpDate
    }

    var caffeineCutoff: Date {
        Calendar.current.date(byAdding: .hour, value: -6, to: idealBedtime) ?? idealBedtime
    }

    var meditationReminder: Date {
        Calendar.current.date(byAdding: .minute, value: -30, to: idealBedtime) ?? idealBedtime
    }
}

// MARK: - Yoga Pose

struct YogaPose: Identifiable, Sendable {
    let id = UUID()
    let name: String
    let sanskritName: String
    let icon: String
    let imageName: String
    let duration: String
    let description: String
    let steps: [String]
    let benefits: [String]
}

// MARK: - Herb

struct Herb: Identifiable, Sendable {
    let id = UUID()
    let name: String
    let scientificName: String
    let icon: String
    let imageName: String
    let description: String
    let usage: String
    let precautions: String
}

// MARK: - Research Article

struct ResearchArticle: Identifiable, Sendable {
    let id = UUID()
    let title: String
    let source: String
    let year: String
    let summary: String
    let keyFindings: [String]
}
