import AppKit

@MainActor
@objc(PBCommitHookFailedSheet)
class PBCommitHookFailedSheet: PBGitXMessageSheet {
    @objc dynamic var commitController: PBGitCommitController?

    @objc(initWithWindowNibName:andController:)
    convenience init(windowNibName: String, andController controller: PBGitCommitController) {
        self.init(windowNibName: windowNibName, windowController: controller.windowController!)
        commitController = controller
    }

    @IBAction func forceCommit(_ sender: Any?) {
        accept(sender)
    }

    override func close(_ sender: Any?) {
        cancel(sender)
    }
}
