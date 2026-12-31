import Foundation

@objc(PBGitVersionParser)
final class PBGitVersionParser: NSObject {
    private static let pattern = try! NSRegularExpression(pattern: "git version ([0-9.]+)")

    @objc(extractGitVersion:)
    static func extractGitVersion(_ versionString: NSString?) -> NSString? {
        guard let versionString,
              let match = pattern.firstMatch(in: versionString as String,
                                             range: NSRange(location: 0, length: versionString.length)),
              match.numberOfRanges == 2 else {
            return nil
        }
        return versionString.substring(with: match.range(at: 1)) as NSString
    }
}
