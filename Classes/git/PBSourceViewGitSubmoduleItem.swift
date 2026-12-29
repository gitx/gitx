import AppKit
import ObjectiveGit

@objc(PBSourceViewGitSubmoduleItem)
class PBSourceViewGitSubmoduleItem: PBSourceViewItem {
    @objc(itemWithSubmodule:)
    class func item(withSubmodule submodule: GTSubmodule) -> PBSourceViewGitSubmoduleItem {
        return PBSourceViewGitSubmoduleItem(submodule: submodule)
    }

    @objc let submodule: GTSubmodule

    init(submodule: GTSubmodule) {
        self.submodule = submodule
        super.init(title: submodule.name, revSpecifier: nil)
    }

    override var title: String {
        submodule.name
    }

    @objc var path: URL? {
        submodule.parentRepository.fileURL?.appendingPathComponent(submodule.path)
    }
}