//
//  PBGitCommitDateFormatter.swift
//  GitX
//
//  Converted from PBGitCommitDateFormatter.m
//

import AppKit

private let pbCommitDateFormatDidChangeNotification = "PBGitCommitDateFormatDidChangeNotification"

private enum PBGitCommitDateFormatterState {
    static var builtSetting: PBCommitDateFormatSetting?
    static var builtCustomFormat: String?
    static var builtDateFormatter: DateFormatter?
    private static var announcedSetting = PBGitDefaults.commitDateFormat()
    private static var announcedCustomFormat = PBGitDefaults.commitDateCustomFormat()
    private static let defaultsObserver = NotificationCenter.default.addObserver(
            forName: UserDefaults.didChangeNotification,
            object: nil,
            queue: nil
        ) { _ in
            userDefaultsChanged()
        }

    static let initialized: Void = {
        _ = announcedSetting
        _ = announcedCustomFormat
        _ = defaultsObserver
    }()

    static func initialize() {
        _ = initialized
    }

    private static func userDefaultsChanged() {
        let setting = PBGitDefaults.commitDateFormat()
        let customFormat = PBGitDefaults.commitDateCustomFormat()
        guard setting != announcedSetting || customFormat != announcedCustomFormat else {
            return
        }

        announcedSetting = setting
        announcedCustomFormat = customFormat
        NotificationCenter.default.post(
            name: Notification.Name(pbCommitDateFormatDidChangeNotification),
            object: nil
        )
    }
}

@objc(PBGitCommitDateFormatter)
class PBGitCommitDateFormatter: Formatter {
    override init() {
        PBGitCommitDateFormatterState.initialize()
        super.init()
    }

    required init?(coder: NSCoder) {
        PBGitCommitDateFormatterState.initialize()
        super.init(coder: coder)
    }

    @objc(dateFormatterForSetting:customFormat:)
    class func dateFormatter(
        for setting: PBCommitDateFormatSetting,
        customFormat: String?
    ) -> DateFormatter {
        PBGitCommitDateFormatterState.initialize()

        let formatter = DateFormatter()
        let pattern = customFormat?.trimmingCharacters(in: .whitespaces)
        if setting == .custom, let pattern, !pattern.isEmpty, let customFormat {
            formatter.dateFormat = customFormat
            return formatter
        }

        formatter.timeStyle = .short
        switch setting {
        case .short:
            formatter.dateStyle = .short
        case .medium:
            formatter.dateStyle = .medium
        default:
            formatter.dateStyle = .long
        }
        return formatter
    }

    @objc(currentDateFormatter)
    class func currentDateFormatter() -> DateFormatter {
        PBGitCommitDateFormatterState.initialize()
        let setting = PBGitDefaults.commitDateFormat()
        let customFormat = setting == .custom ? PBGitDefaults.commitDateCustomFormat() : nil

        if PBGitCommitDateFormatterState.builtDateFormatter == nil
            || PBGitCommitDateFormatterState.builtSetting != setting
            || PBGitCommitDateFormatterState.builtCustomFormat != customFormat {
            PBGitCommitDateFormatterState.builtSetting = setting
            PBGitCommitDateFormatterState.builtCustomFormat = customFormat
            PBGitCommitDateFormatterState.builtDateFormatter = dateFormatter(for: setting, customFormat: customFormat)
        }

        return PBGitCommitDateFormatterState.builtDateFormatter!
    }

    @objc(sizingDateStringForSetting:customFormat:)
    class func sizingDateString(
        for setting: PBCommitDateFormatSetting,
        customFormat: String?
    ) -> String {
        dateFormatter(for: setting, customFormat: customFormat).string(from: sizingDate)
    }

    @objc(sizingDateString)
    class func sizingDateString() -> String {
        currentDateFormatter().string(from: sizingDate)
    }

    override func string(for obj: Any?) -> String? {
        guard let date = obj as? Date else {
            return nil
        }
        return type(of: self).currentDateFormatter().string(from: date)
    }

    private static let sizingDate: Date = {
        var components = DateComponents()
        components.year = 2026
        components.month = 9
        components.day = 28
        components.hour = 22
        components.minute = 58
        components.second = 58
        return Calendar.current.date(from: components)!
    }()
}
