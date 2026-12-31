import Foundation

@objc(PBGitWorktreePorcelainRecord)
final class PBGitWorktreePorcelainRecord: NSObject {
    @objc var path: NSString = ""
    @objc var head: NSString?
    @objc var branchRefName: NSString?
    @objc var bare = false
    @objc var detached = false
    @objc var current = false
    @objc var main = false
    @objc var locked = false
    @objc var lockReason: NSString?
    @objc var prunable = false
    @objc var prunableReason: NSString?
}

@objc(PBGitWorktreePorcelainParser)
final class PBGitWorktreePorcelainParser: NSObject {
    @objc(parse:currentWorktreeAtPath:decodeReason:)
    static func parse(
        _ porcelain: NSString?,
        currentWorktreeAtPath currentPath: NSString?,
        decodeReason: (NSString) -> NSString
    ) -> [PBGitWorktreePorcelainRecord] {
        guard let porcelain else { return [] }

        let standardizedCurrent = currentPath?.standardizingPath
        var records: [PBGitWorktreePorcelainRecord] = []
        var record: PBGitWorktreePorcelainRecord?

        for component in porcelain.components(separatedBy: "\n") {
            let line = component as NSString
            if line.hasPrefix("worktree ") {
                let next = PBGitWorktreePorcelainRecord()
                next.path = line.substring(from: 9) as NSString
                if let standardizedCurrent {
                    next.current = (next.path.standardizingPath as NSString).isEqual(to: standardizedCurrent)
                }
                next.main = records.isEmpty
                records.append(next)
                record = next
                continue
            }

            guard let current = record else { continue }
            if line.length == 0 {
                record = nil
            } else if line.isEqual(to: "bare") {
                current.bare = true
            } else if line.isEqual(to: "detached") {
                current.detached = true
            } else if line.hasPrefix("HEAD ") {
                current.head = line.substring(from: 5) as NSString
            } else if line.hasPrefix("branch ") {
                current.branchRefName = line.substring(from: 7) as NSString
            } else if line.isEqual(to: "locked") {
                current.locked = true
            } else if line.hasPrefix("locked ") {
                current.locked = true
                current.lockReason = decodeReason(line.substring(from: 7) as NSString)
            } else if line.isEqual(to: "prunable") {
                current.prunable = true
            } else if line.hasPrefix("prunable ") {
                current.prunable = true
                current.prunableReason = decodeReason(line.substring(from: 9) as NSString)
            }
        }

        return records
    }
}
