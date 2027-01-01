import Foundation

@objc(PBGitRefClassifier)
final class PBGitRefClassifier: NSObject {
    @objc(isBranch:)
    static func isBranch(_ ref: NSString?) -> Bool {
        ref?.hasPrefix(kGitXBranchRefPrefix) ?? false
    }

    @objc(isTag:)
    static func isTag(_ ref: NSString?) -> Bool {
        ref?.hasPrefix(kGitXTagRefPrefix) ?? false
    }

    @objc(isRemote:)
    static func isRemote(_ ref: NSString?) -> Bool {
        ref?.hasPrefix(kGitXRemoteRefPrefix) ?? false
    }

    @objc(isStash:)
    static func isStash(_ ref: NSString?) -> Bool {
        ref?.hasPrefix(kGitXStashRefPrefix) ?? false
    }

    @objc(hasRemoteBranchComponents:)
    static func hasRemoteBranchComponents(_ ref: NSString?) -> Bool {
        guard let ref else { return false }
        return ref.components(separatedBy: "/").count > 3
    }
}
