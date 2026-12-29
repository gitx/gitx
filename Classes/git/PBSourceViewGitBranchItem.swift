import AppKit

@objc(PBSourceViewGitBranchItem)
class PBSourceViewGitBranchItem: PBSourceViewItem {
    @objc(branchItemWithRevSpec:)
    class func branchItem(withRevSpec revSpecifier: PBGitRevSpecifier) -> PBSourceViewGitBranchItem {
        return PBSourceViewGitBranchItem(title: (revSpecifier.description as NSString).lastPathComponent,
                                         revSpecifier: revSpecifier)
    }

    override var iconName: String {
        "BranchTemplate"
    }
}