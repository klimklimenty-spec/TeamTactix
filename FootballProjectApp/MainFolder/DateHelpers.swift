//
//  DateHelpers.swift
//  FootballTrainer
//
//  Created by D K on 02.06.2025.
//

import Foundation

struct DateHelpers {
    static func getRelativeDateString(for date: Date, comparedTo today: Date = Date()) -> String {
        let calendar = Calendar.current
        
        if calendar.isDateInToday(date) {
            return "Today"
        } else if calendar.isDateInTomorrow(date) {
            return "Tomorrow"
        } else if calendar.isDateInYesterday(date) {
            return "Yesterday"
        }

        let startOfToday = calendar.startOfDay(for: today)
        let startOfGivenDate = calendar.startOfDay(for: date)
        
        let components = calendar.dateComponents([.day, .weekOfYear], from: startOfToday, to: startOfGivenDate)
        
        if let day = components.day {
            if day > 0 && day < 7 {
                if calendar.component(.weekOfYear, from: startOfToday) == calendar.component(.weekOfYear, from: startOfGivenDate) &&
                   calendar.component(.yearForWeekOfYear, from: startOfToday) == calendar.component(.yearForWeekOfYear, from: startOfGivenDate) {
                     return "This week"
                 }
            }
            if day >= 7 && day < 14 {
                var oneWeekLaterComponents = DateComponents()
                oneWeekLaterComponents.weekOfYear = 1
                if let nextWeekStartDate = calendar.date(byAdding: oneWeekLaterComponents, to: startOfToday),
                   calendar.component(.weekOfYear, from: nextWeekStartDate) == calendar.component(.weekOfYear, from: startOfGivenDate) &&
                   calendar.component(.yearForWeekOfYear, from: nextWeekStartDate) == calendar.component(.yearForWeekOfYear, from: startOfGivenDate) {
                    return "Next week"
                }
            }
        }
        
        if let day = components.day, day >= 0 {
            if day < 7 { return "This week" }
            else if day < 14 { return "Next week" }
            else {
                let formatter = DateFormatter()
                formatter.dateFormat = "MMMM"
                return formatter.string(from: date)
            }
        }

        return ""
    }

    static func formatTrainingTime(start: Date, durationMinutes: Int) -> String {
        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "h:mm a"

        let endTime = Calendar.current.date(byAdding: .minute, value: durationMinutes, to: start)!
        return "\(timeFormatter.string(from: start)) - \(timeFormatter.string(from: endTime))"
    }
    
    static func formatShortDate(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMM d"
        return formatter.string(from: date)
    }
}

struct ScheduledTrainingsGroup: Identifiable {
    let id: Date
    var date: Date
    var relativeDateString: String
    var trainings: [TrainingSessionObject]
}
