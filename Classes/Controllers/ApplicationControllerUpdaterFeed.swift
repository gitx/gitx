import Foundation

@objc(ApplicationControllerUpdaterFeed)
class ApplicationControllerUpdaterFeed: NSObject {
    @objc(parametersWithBundleVersion:gitVersion:)
    static func parameters(bundleVersion: Any?, gitVersion: Any?) -> NSMutableArray {
        let parameters = NSMutableArray()
        if let bundleVersion {
            parameters.add([
                "key": "CFBundleGitVersion",
                "displayKey": "Full Version",
                "value": bundleVersion,
                "displayValue": bundleVersion
            ] as NSDictionary)
        }
        if let gitVersion {
            parameters.add([
                "key": "gitVersion",
                "displayKey": "git Version",
                "value": gitVersion,
                "displayValue": gitVersion
            ] as NSDictionary)
        }
        return parameters
    }
}
