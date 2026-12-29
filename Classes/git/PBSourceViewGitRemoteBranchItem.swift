import AppKit

@objc(PBSourceViewGitRemoteBranchItem)
class PBSourceViewGitRemoteBranchItem: PBSourceViewItem {
    @objc(remoteBranchItemWithRevSpec:)
    class func remoteBranchItem(withRevSpec revSpecifier: PBGitRevSpecifier) -> PBSourceViewGitRemoteBranchItem {
        return PBSourceViewGitRemoteBranchItem(title: (revSpecifier.description as NSString).lastPathComponent,
                                               revSpecifier: revSpecifier)
    }

    override var iconName: String {
        "RemoteBranchTemplate"
    }
}