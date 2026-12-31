import AppKit

@objc(PBGitXMessageSheet)
@MainActor
class PBGitXMessageSheet: PBGitXMessageSheetCompatibility {
    @objc(beginMessageSheetWithMessageText:infoText:completionHandler:)
    dynamic func beginMessageSheet(withMessageText message: NSString?, infoText info: NSString?,
                                   completionHandler handler: ((Any, NSApplication.ModalResponse) -> Void)?) {
        _ = window
        PBGitXMessageSheetSetMessage(self, message)
        PBGitXMessageSheetSetInfo(self, info)
        resizeWindow()
        begin(completionHandler: handler)
    }

    @objc(closeMessageSheet:)
    @IBAction dynamic func close(_ sender: Any?) {
        accept(sender)
    }
}
