//
//  GitXRelativeDateFormatter.swift
//  GitX
//
//  Converted from GitXRelativeDateFormatter.m
//  Original by Nathan Kinsinger, Copyright 2010.
//

import Foundation

private let minute = 60
private let hour = 60 * minute
private let week = 7

@objc(GitXRelativeDateFormatter)
final class GitXRelativeDateFormatter: Formatter {
    private static let midnightFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    override func string(for obj: Any?) -> String? {
        guard let date = obj as? Date else { return nil }

        let now = Date()
        let secondsAgo = Int(now.timeIntervalSince(date).rounded())

        if secondsAgo < 0 { return "In the future!" }
        if secondsAgo < minute { return "seconds ago" }
        if secondsAgo < 2 * minute { return "1 minute ago" }
        if secondsAgo < hour { return "\(secondsAgo / minute) minutes ago" }
        if secondsAgo < 2 * hour { return "1 hour ago" }

        let formatter = Self.midnightFormatter
        let midnightOnTargetDate = formatter.date(from: formatter.string(from: date))!
        let midnightToday = formatter.date(from: formatter.string(from: now))!

        let components = Calendar.current.dateComponents(
            [.year, .month, .day],
            from: midnightOnTargetDate,
            to: midnightToday
        )
        let yearsAgo = components.year ?? 0
        let monthsAgo = components.month ?? 0
        let daysAgo = components.day ?? 0

        if yearsAgo == 0 {
            if monthsAgo == 0 {
                if daysAgo == 0 || secondsAgo < 6 * hour {
                    return "\(secondsAgo / hour) hours ago"
                }
                if daysAgo == 1 { return "Yesterday" }
                if daysAgo >= 2 * week { return "\(daysAgo / week) weeks ago" }
                return "\(daysAgo) days ago"
            }
            if monthsAgo == 1 { return "1 month ago" }
            return "\(monthsAgo) months ago"
        }

        if yearsAgo == 1 {
            if monthsAgo == 0 { return "1 year ago" }
            if monthsAgo == 1 { return "1 year 1 month ago" }
            return "1 year \(monthsAgo) months ago"
        }

        return "\(yearsAgo) years ago"
    }
}

