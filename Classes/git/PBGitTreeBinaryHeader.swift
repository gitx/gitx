import Foundation

@objc(PBGitTreeBinaryHeader)
final class PBGitTreeBinaryHeader: NSObject {
    @objc(containsNullIn:)
    static func containsNull(in contents: NSString?) -> Bool {
        guard let contents else { return false }
        let length = contents.length >= 8000 ? 7999 : contents.length
        return contents.range(of: "\0", options: [], range: NSRange(location: 0, length: length)).location != NSNotFound
    }
}
