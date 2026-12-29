import AppKit

@objc(PBSourceViewGitWorktreeItem)
class PBSourceViewGitWorktreeItem: PBSourceViewItem {
    @objc(itemWithWorktree:)
    class func item(withWorktree worktree: PBGitWorktree) -> PBSourceViewGitWorktreeItem {
        return PBSourceViewGitWorktreeItem(worktree: worktree)
    }

    // The row stands for the branch parked here, so it carries that branch's rev
    // specifier: selecting it moves the history list, exactly as the branch row did
    // before it moved into this group.
    @objc(revSpecifierForWorktree:)
    class func revSpecifier(forWorktree worktree: PBGitWorktree) -> PBGitRevSpecifier? {
        guard let branchRefName = worktree.branchRefName else {
            return nil
        }

        return PBGitRevSpecifier(ref: PBGitRef(from: branchRefName))
    }

    @objc let worktree: PBGitWorktree

    init(worktree: PBGitWorktree) {
        self.worktree = worktree
        super.init(title: (worktree.path as NSString).lastPathComponent,
                   revSpecifier: PBSourceViewGitWorktreeItem.revSpecifier(forWorktree: worktree))
    }

    override var title: String {
        headDescription
    }

    @objc var URL: Foundation.URL {
        Foundation.URL(fileURLWithPath: worktree.path)
    }

    override var iconName: String {
        "WorktreeBranchTemplate"
    }

    // This is the row's own text, so a worktree with no branch to name it falls
    // back to the directory rather than to the whole path.
    var headDescription: String {
        if worktree.isBare {
            return NSLocalizedString("Bare repository", comment: "Sidebar row for a bare worktree")
        }

        if worktree.isDetached {
            let head = worktree.head
            let shortHead: String
            if let head = head, (head as NSString).length > 7 {
                shortHead = (head as NSString).substring(to: 7)
            } else {
                shortHead = head ?? "?"
            }
            return String(format: NSLocalizedString("Detached at %@", comment: "Sidebar row for a detached worktree"), shortHead)
        }

        var branch = worktree.branchRefName
        if let branchName = branch, branchName.hasPrefix("refs/heads/") {
            branch = String(branchName.dropFirst("refs/heads/".count))
        }

        return branch ?? (worktree.path as NSString).lastPathComponent
    }

    var folderIsMissing: Bool {
        !FileManager.default.fileExists(atPath: worktree.path)
    }

    @objc(isUnavailable)
    var unavailable: Bool {
        worktree.isPrunable || worktree.hasBrokenLink || folderIsMissing
    }

    @objc var statusDescription: String {
        var parts = [headDescription]

        if worktree.isCurrent {
            parts.append(NSLocalizedString("This is the worktree you have open", comment: "Sidebar tooltip for the current worktree"))
        }

        if worktree.isLocked {
            let reason = worktree.lockReason
            if let reason = reason, !reason.isEmpty {
                parts.append(String(format: NSLocalizedString("Locked: %@", comment: "Sidebar tooltip for a locked worktree with a reason"), reason))
            } else {
                parts.append(NSLocalizedString("Locked", comment: "Sidebar tooltip for a locked worktree"))
            }
        }

        if let movedPath = worktree.movedPath {
            parts.append(String(format: NSLocalizedString("Moved with this repository to \"%@\", and its link to this repository is broken", comment: "Sidebar tooltip for a worktree that moved along with the main repository"), movedPath))
        } else if worktree.hasBrokenLink {
            parts.append(NSLocalizedString("Its link to this repository is broken", comment: "Sidebar tooltip for a worktree that can no longer find the moved main repository"))
        } else if worktree.isPrunable {
            let reason = worktree.prunableReason
            if let reason = reason, !reason.isEmpty {
                parts.append(String(format: NSLocalizedString("Prunable: %@", comment: "Sidebar tooltip for a prunable worktree with a reason"), reason))
            } else {
                parts.append(NSLocalizedString("Prunable", comment: "Sidebar tooltip for a prunable worktree"))
            }
        } else if folderIsMissing {
            parts.append(NSLocalizedString("Its folder is not there", comment: "Sidebar tooltip for a worktree whose folder is missing, which git has not reported as prunable"))
        }

        parts.append(worktree.path)

        return parts.joined(separator: "\n")
    }
}