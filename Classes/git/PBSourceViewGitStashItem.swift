import AppKit

@objc(PBSourceViewGitStashItem)
class PBSourceViewGitStashItem: PBSourceViewItem {
    @objc(itemWithStash:)
    class func item(withStash stash: PBGitStash) -> PBSourceViewGitStashItem {
        return PBSourceViewGitStashItem(stash: stash)
    }

    @objc let stash: PBGitStash

    init(stash: PBGitStash) {
        let title = "@{\(stash.index)}: \(stash.message ?? "(null)")"
        let spec = PBGitRevSpecifier(ref: stash.ref)

        self.stash = stash
        super.init(title: title, revSpecifier: spec)
    }

    override func ref() -> PBGitRef? {
        stash.ref
    }
}