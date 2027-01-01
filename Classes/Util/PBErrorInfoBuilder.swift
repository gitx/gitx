import Foundation

@objc(PBErrorInfoBuilder)
class PBErrorInfoBuilder: NSObject {
    @objc(addRequiredValuesTo:description:failureReason:underlyingError:)
    class func addRequiredValues(to errorInfo: NSMutableDictionary, description: NSString,
                                 failureReason: NSString, underlyingError: NSError?) {
        errorInfo[NSLocalizedDescriptionKey] = description
        errorInfo[NSLocalizedFailureReasonErrorKey] = failureReason
        if let underlyingError {
            errorInfo[NSUnderlyingErrorKey] = underlyingError
        }
    }
}
