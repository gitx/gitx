import AppKit

@objc(PBDiffWindowController)
class PBDiffWindowController: NSWindowController {
    @objc(showDiff:)
    class func showDiff(_ diff: String?) {
        let diffController = PBDiffWindowController(diff: diff)
        diffController.showWindow(PBDiffWindowController.self)
    }

    // The original asserted startCommit was non-nil with NSParameterAssert;
    // the parameter is non-optional here, so a nil from Objective-C traps on
    // the unwrap instead.  filePaths and diffCommit may be nil — the same as
    // in Objective-C, where performDiff:against:forFiles: substitutes the HEAD
    // commit for a nil diffCommit and treats nil filePaths as "all files".
    // repository is weak, so a nil repository yields a nil diff, matching the
    // Objective-C message-to-nil behavior.
    @objc(showDiffWindowWithFiles:fromCommit:diffCommit:)
    class func showDiffWindow(withFiles filePaths: [Any]?, fromCommit startCommit: PBGitCommit, diffCommit: PBGitCommit?) {
        let diff = startCommit.repository?.performDiff(startCommit, against: diffCommit, forFiles: filePaths)

        PBDiffWindowController.showDiff(diff)
    }

    @objc let diff: String?

    init(diff: String?) {
        self.diff = diff
        super.init(windowNibName: "PBDiffWindow")
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}