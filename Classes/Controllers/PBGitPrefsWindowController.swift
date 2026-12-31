import AppKit

@objc(PBGitPrefsWindowController)
@MainActor
class PBGitPrefsWindowController: PBGitPrefsWindowControllerCompatibility {
    override func showWindow(_ sender: Any?) {
        _ = window
        loadValues()
        super.showWindow(sender)
    }

    override func cancelOperation(_ sender: Any?) {
        close()
    }

    @objc(boolValueForConfigString:)
    dynamic func boolValueForConfigString(_ value: NSString?) -> Bool {
        guard let value, value.length > 0 else { return true }
        return value.caseInsensitiveCompare("true") == .orderedSame
            || value.isEqual(to: "1")
            || value.caseInsensitiveCompare("yes") == .orderedSame
    }

    @objc(stringValue:isEqualToConfigValue:)
    dynamic func stringValue(_ newValue: NSString?, isEqualToConfigValue oldValue: NSString?) -> Bool {
        let newIsEmpty = (newValue?.length ?? 0) == 0
        let oldIsEmpty = (oldValue?.length ?? 0) == 0
        if newIsEmpty || oldIsEmpty {
            return newIsEmpty && oldIsEmpty
        }
        return PBGitPrefsConfigStringsEqual(newValue!, oldValue!)
    }
}
