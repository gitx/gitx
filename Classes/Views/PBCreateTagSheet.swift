import AppKit

@MainActor
@objc(PBCreateTagSheet)
class PBCreateTagSheet: RJModalRepoSheet {
    @objc dynamic var targetRefish: PBGitRefish?
    @IBOutlet dynamic weak var tagNameField: NSTextField!
    @IBOutlet dynamic var tagMessageText: NSTextView!
    @IBOutlet dynamic weak var errorMessageField: NSTextField!

    @objc(beginCreateTagSheetAtRefish:completionHandler:)
    dynamic func beginCreateTagSheet(at refish: PBGitRefish?,
                                    completionHandler handler: ((Any, NSApplication.ModalResponse) -> Void)?) {
        targetRefish = refish
        _ = window
        errorMessageField?.stringValue = ""
        begin(completionHandler: handler)
    }

    @IBAction func createTag(_ sender: Any?) {
        let tagName = tagNameField.stringValue
        errorMessageField?.isHidden = true
        let refName = "refs/tags/" + tagName
        if !repository.checkRefFormat(refName) {
            errorMessageField?.stringValue = NSLocalizedString(
                "Invalid name", comment: "Error message for create tag command when the entered name cannot be used as a tag name"
            )
            errorMessageField?.isHidden = false
            return
        }

        for rev in repository.branches ?? [] {
            if tagName == rev.ref()?.tagName {
                errorMessageField?.stringValue = NSLocalizedString(
                    "Tag already exists", comment: "Error message for create tag command when the entered tag name already exists"
                )
                errorMessageField?.isHidden = false
                return
            }
        }
        accept(sender)
    }

    @IBAction func closeCreateTagSheet(_ sender: Any?) {
        cancel(sender)
    }
}
