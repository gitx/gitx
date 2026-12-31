import AppKit

@objc(RJModalRepoSheet)
@MainActor
class RJModalRepoSheetSwift: RJModalRepoSheetCompatibility {
    @objc(beginSheetWithCompletionHandler:)
    dynamic func beginSheet(withCompletionHandler handler: ((Any, NSApplication.ModalResponse) -> Void)?) {
        completionHandler = handler
        presentSheet()
    }

    @objc(presentSheet)
    dynamic func presentSheet() {
        pb_present { [self] response in
            guard response != .stop else { return }
            completionHandler?(self, response)
        }
    }

    @objc(endSheetWithReturnCode:)
    dynamic func endSheet(withReturnCode returnCode: NSApplication.ModalResponse) {
        pb_end(withReturnCode: returnCode)
    }

    @IBAction @objc(acceptSheet:)
    dynamic func acceptSheet(_ sender: Any?) {
        endSheet(withReturnCode: .OK)
    }

    @IBAction @objc(cancelSheet:)
    dynamic func cancelSheet(_ sender: Any?) {
        endSheet(withReturnCode: .cancel)
    }

    @objc(show)
    dynamic func show() {
        presentSheet()
    }

    @objc(hide)
    dynamic func hide() {
        endSheet(withReturnCode: .stop)
    }

    @objc(dismiss)
    dynamic func dismiss() {
        endSheet(withReturnCode: .abort)
    }

    @IBAction @objc(cancelOperation:)
    override dynamic func cancelOperation(_ sender: Any?) {
        cancelSheet(self)
    }
}
