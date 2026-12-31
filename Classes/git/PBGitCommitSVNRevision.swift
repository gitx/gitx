import Foundation

@objc(PBGitCommitSVNRevision)
class PBGitCommitSVNRevision: NSObject {
    @objc(revisionFromMessage:)
    static func revision(from message: NSString?) -> NSString? {
        guard let message else { return nil }
        let expression = try! NSRegularExpression(pattern: "^git-svn-id: .*@(\\d+) .*$", options: .anchorsMatchLines)
        let matches = expression.matches(in: message as String, range: NSRange(location: 0, length: message.length))
        guard let match = matches.last else { return nil }
        return message.substring(with: match.range(at: 1)) as NSString
    }
}
