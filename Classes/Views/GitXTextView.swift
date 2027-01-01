import AppKit

@MainActor
@objc(GitXTextView)
class GitXTextView: NSTextView {
    private enum Preference {
        static let dash = "GitXTextViewAutomaticDashSubstitutionEnabled"
        static let data = "GitXTextViewAutomaticDataDetectionEnabled"
        static let link = "GitXTextViewAutomaticLinkDetectionEnabled"
        static let quote = "GitXTextViewAutomaticQuoteSubstitutionEnabled"
        static let spelling = "GitXTextViewAutomaticSpellingCorrectionEnabled"
        static let replacement = "GitXTextViewAutomaticTextReplacementEnabled"
        static let smartInsertDelete = "GitXTextViewSmartInsertDeleteEnabled"
    }

    override func awakeFromNib() {
        super.awakeFromNib()
        let defaults = UserDefaults.standard
        super.isAutomaticDashSubstitutionEnabled = defaults.bool(forKey: Preference.dash)
        super.isAutomaticDataDetectionEnabled = defaults.bool(forKey: Preference.data)
        super.isAutomaticLinkDetectionEnabled = defaults.bool(forKey: Preference.link)
        super.isAutomaticQuoteSubstitutionEnabled = defaults.bool(forKey: Preference.quote)
        super.isAutomaticSpellingCorrectionEnabled = defaults.bool(forKey: Preference.spelling)
        super.isAutomaticTextReplacementEnabled = defaults.bool(forKey: Preference.replacement)
        super.smartInsertDeleteEnabled = defaults.bool(forKey: Preference.smartInsertDelete)
    }

    override var isAutomaticDashSubstitutionEnabled: Bool {
        get { super.isAutomaticDashSubstitutionEnabled }
        set {
            UserDefaults.standard.set(newValue, forKey: Preference.dash)
            super.isAutomaticDashSubstitutionEnabled = newValue
        }
    }

    override var isAutomaticDataDetectionEnabled: Bool {
        get { super.isAutomaticDataDetectionEnabled }
        set {
            UserDefaults.standard.set(newValue, forKey: Preference.data)
            super.isAutomaticDataDetectionEnabled = newValue
        }
    }

    override var isAutomaticLinkDetectionEnabled: Bool {
        get { super.isAutomaticLinkDetectionEnabled }
        set {
            UserDefaults.standard.set(newValue, forKey: Preference.link)
            super.isAutomaticLinkDetectionEnabled = newValue
        }
    }

    override var isAutomaticQuoteSubstitutionEnabled: Bool {
        get { super.isAutomaticQuoteSubstitutionEnabled }
        set {
            UserDefaults.standard.set(newValue, forKey: Preference.quote)
            super.isAutomaticQuoteSubstitutionEnabled = newValue
        }
    }

    override var isAutomaticSpellingCorrectionEnabled: Bool {
        get { super.isAutomaticSpellingCorrectionEnabled }
        set {
            UserDefaults.standard.set(newValue, forKey: Preference.spelling)
            super.isAutomaticSpellingCorrectionEnabled = newValue
        }
    }

    override var isAutomaticTextReplacementEnabled: Bool {
        get { super.isAutomaticTextReplacementEnabled }
        set {
            UserDefaults.standard.set(newValue, forKey: Preference.replacement)
            super.isAutomaticTextReplacementEnabled = newValue
        }
    }

    override var smartInsertDeleteEnabled: Bool {
        get { super.smartInsertDeleteEnabled }
        set {
            UserDefaults.standard.set(newValue, forKey: Preference.smartInsertDelete)
            super.smartInsertDeleteEnabled = newValue
        }
    }
}
