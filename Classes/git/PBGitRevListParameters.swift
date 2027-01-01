import Foundation

@objc(PBGitRevListParameters)
final class PBGitRevListParameters: NSObject {
    @objc(removeParameter:from:)
    static func removeParameter(_ name: NSString, from parameters: NSMutableArray?) -> Bool {
        // A nil Objective-C receiver returns zero for indexOfObject:.
        guard let parameters else { return true }
        let index = parameters.index(of: name)
        guard index != NSNotFound else { return false }
        parameters.removeObject(at: index)
        return true
    }
}
