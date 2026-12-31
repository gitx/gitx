import Foundation
import ObjectiveGit

@objc(PBGitStash)
class PBGitStash: NSObject {
    @objc let index: Int
    @objc let commit: PBGitCommit
    @objc let message: NSString?
    @objc let indexCommit: PBGitCommit
    @objc let ancestorCommit: PBGitCommit

    @objc(initWithRepository:stashOID:index:message:)
    init(repository: PBGitRepository?, stashOID: GTOID?, index: Int, message: NSString?) {
        self.index = index
        self.message = message
        let gtCommit = PBGitStashLookupCommit(repository, stashOID)
        let parents = PBGitStashParents(gtCommit)
        let gtIndexCommit = PBGitStashParentCommit(parents, 1)
        let gtAncestorCommit = PBGitStashParentCommit(parents, 0)
        self.commit = PBGitStashWrapCommit(repository, gtCommit)
        self.indexCommit = PBGitStashWrapCommit(repository, gtIndexCommit)
        self.ancestorCommit = PBGitStashWrapCommit(repository, gtAncestorCommit)
        super.init()
    }

    override var description: String {
        "stash@{\(index)}: \((message as String?) ?? "(null)")"
    }

    @objc var ref: PBGitRef {
        PBGitRef(string: "refs/stash@{\(index)}")
    }
}
