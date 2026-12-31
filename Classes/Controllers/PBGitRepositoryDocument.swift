import AppKit

@objc(PBGitRepositoryDocument)
@MainActor
class PBGitRepositoryDocument: PBGitRepositoryDocumentCompatibility {
    override var isDocumentEdited: Bool {
        false
    }

    @objc(showCommitView:)
    @IBAction dynamic func showCommitView(_ sender: Any?) {
        windowController()?.showCommitView(sender)
    }

    @objc(showHistoryView:)
    @IBAction dynamic func showHistoryView(_ sender: Any?) {
        windowController()?.showHistoryView(sender)
    }
}
