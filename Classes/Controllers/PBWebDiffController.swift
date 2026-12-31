import Cocoa

@objc(PBWebDiffController)
@MainActor
class PBWebDiffController: PBWebController {
    @IBOutlet dynamic var diffController: AnyObject?

    override func awakeFromNib() {
        PBWebDiffPrepare(self)
        super.awakeFromNib()
        PBWebDiffObserve(self, diffController)
    }

    @objc(didLoad)
    dynamic func didLoad() {
        showDiff(PBWebDiffCurrentDiff(diffController))
    }

    @objc(showDiff:)
    dynamic func showDiff(_ diff: String?) {
        guard let diff, PBWebDiffFinishedLoading(self) else { return }
        if diff.isEmpty {
            PBWebDiffCallScript(self, "setMessage", "There are no differences")
        } else {
            PBWebDiffCallScript(self, "showDiff", diff)
        }
    }
}
