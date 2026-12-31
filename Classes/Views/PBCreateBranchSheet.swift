import Cocoa

@objc(PBCreateBranchSheet)
class PBCreateBranchSheet: RJModalRepoSheet {
    // Objective-C subclasses and the nib access these properties dynamically.
    @objc dynamic var startRefish: PBGitRefish!
    @objc dynamic var selectedRef: PBGitRef!
    @objc dynamic var shouldCheckoutBranch = false

    @IBOutlet dynamic weak var branchNameField: NSTextField!
    @IBOutlet dynamic weak var errorMessageField: NSTextField!

    @objc(beginCreateBranchSheetAtRefish:completionHandler:)
    func beginCreateBranchSheet(atRefish ref: PBGitRefish?,
                                completionHandler handler: ((Any, NSApplication.ModalResponse) -> Void)?) {
        _ = window
        errorMessageField?.stringValue = ""
        shouldCheckoutBranch = PBGitDefaults.shouldCheckoutBranch()

        if PBCreateBranchSheetIsRemoteBranch(startRefish), let shortName = startRefish.shortName() {
            var components = shortName.components(separatedBy: "/")
            if components.count > 1 {
                components.removeFirst()
                branchNameField?.stringValue = components.joined(separator: "/")
            }
        }
        begin(completionHandler: handler)
    }

    @IBAction func createBranch(_ sender: Any?) {
        let name = branchNameField.stringValue
        selectedRef = PBGitRef(from: kGitXBranchRefPrefix + name)

        guard PBCreateBranchSheetRepository(self)?.checkRefFormat(selectedRef.ref) == true else {
            errorMessageField.stringValue = NSLocalizedString("Invalid name", comment: "Error message for create branch command when the entered name cannot be used as a branch name")
            errorMessageField.isHidden = false
            return
        }

        guard PBCreateBranchSheetRepository(self)?.refExists(selectedRef) != true else {
            errorMessageField.stringValue = NSLocalizedString("Branch already exists", comment: "Error message for create branch command")
            errorMessageField.isHidden = false
            return
        }

        accept(sender)
    }

    @IBAction func closeCreateBranchSheet(_ sender: Any?) {
        cancel(sender)
    }
}
