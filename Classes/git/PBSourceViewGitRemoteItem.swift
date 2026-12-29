import AppKit

@objc(PBSourceViewGitRemoteItem)
class PBSourceViewGitRemoteItem: PBSourceViewItem {
    @objc(remoteItemWithTitle:)
    class func remoteItem(withTitle title: String) -> PBSourceViewGitRemoteItem {
        return PBSourceViewGitRemoteItem(title: title, revSpecifier: nil)
    }

    override var iconName: String {
        "RemoteTemplate"
    }

    override func ref() -> PBGitRef? {
        return PBGitRef(from: kGitXRemoteRefPrefix + title)
    }
}