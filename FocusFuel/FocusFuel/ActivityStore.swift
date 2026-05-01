// FocusFuel
// Created by Jibran Ahmed

import Foundation
import Combine

struct ActivityEntry: Identifiable, Codable {
    var id: UUID = UUID()
    var date: Date
    var count: Int
}

struct Trophy: Identifiable {
    let id: Int
    let name: String
    let emoji: String
    let required: Int
    let description: String
}

class ActivityStore: ObservableObject {
    @Published var entries: [ActivityEntry] = []
    @Published var dailyGoal: Int = 5

    private let entriesKey = "focusfuel_entries"
    private let goalKey = "focusfuel_goal"

    init() {
        load()
    }

    // MARK: - Computed Properties

    var todayEntry: ActivityEntry? {
        entries.first { Calendar.current.isDateInToday($0.date) }
    }

    var todayCount: Int {
        todayEntry?.count ?? 0
    }

    var currentStreak: Int {
        var streak = 0
        let calendar = Calendar.current
        var checkDate = calendar.startOfDay(for: Date())

        // Check today first
        if entries.contains(where: { calendar.isDate($0.date, inSameDayAs: checkDate) && $0.count > 0 }) {
            streak = 1
            checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate)!
        } else {
            // Start from yesterday if today has nothing
            checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate)!
        }

        while true {
            if entries.contains(where: { calendar.isDate($0.date, inSameDayAs: checkDate) && $0.count > 0 }) {
                streak += 1
                checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate)!
            } else {
                break
            }
        }
        return streak
    }

    var totalActivities: Int {
        entries.reduce(0) { $0 + $1.count }
    }

    var weekData: [(day: String, count: Int)] {
        let calendar = Calendar.current
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return (0..<7).reversed().map { offset in
            let date = calendar.date(byAdding: .day, value: -offset, to: Date())!
            let count = entries.first(where: { calendar.isDate($0.date, inSameDayAs: date) })?.count ?? 0
            return (day: formatter.string(from: date), count: count)
        }
    }

    // MARK: - Actions

    func logActivity() {
        let calendar = Calendar.current
        if let index = entries.firstIndex(where: { calendar.isDateInToday($0.date) }) {
            entries[index].count += 1
        } else {
            entries.append(ActivityEntry(date: Date(), count: 1))
        }
        save()
    }

    func deleteEntry(_ entry: ActivityEntry) {
        entries.removeAll { $0.id == entry.id }
        save()
    }

    func updateEntry(_ entry: ActivityEntry, count: Int) {
        if let index = entries.firstIndex(where: { $0.id == entry.id }) {
            entries[index].count = max(0, count)
        }
        save()
    }

    func setGoal(_ goal: Int) {
        dailyGoal = goal
        UserDefaults.standard.set(goal, forKey: goalKey)
    }

    // MARK: - Persistence

    private func save() {
        if let encoded = try? JSONEncoder().encode(entries) {
            UserDefaults.standard.set(encoded, forKey: entriesKey)
        }
    }

    private func load() {
        if let data = UserDefaults.standard.data(forKey: entriesKey),
           let decoded = try? JSONDecoder().decode([ActivityEntry].self, from: data) {
            entries = decoded
        }
        dailyGoal = UserDefaults.standard.integer(forKey: goalKey)
        if dailyGoal == 0 { dailyGoal = 5 }
    }
}

// MARK: - Trophies

let allTrophies: [Trophy] = [
    Trophy(id: 1, name: "First Step",   emoji: "🌱", required: 1,   description: "Complete your first activity"),
    Trophy(id: 2, name: "Getting Warm", emoji: "🔥", required: 10,  description: "Complete 10 activities"),
    Trophy(id: 3, name: "On a Roll",    emoji: "⚡️", required: 25,  description: "Complete 25 activities"),
    Trophy(id: 4, name: "Committed",    emoji: "💪", required: 50,  description: "Complete 50 activities"),
    Trophy(id: 5, name: "Centurion",    emoji: "🏆", required: 100, description: "Complete 100 activities"),
    Trophy(id: 6, name: "Legend",       emoji: "👑", required: 250, description: "Complete 250 activities"),
]
