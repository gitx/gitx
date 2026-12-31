import Foundation

@objc(PBDialogWarning)
class PBDialogWarningModel: NSObject {
    private let storedIdentifier: NSString?
    private let storedTitle: NSString?
    private let storedDetail: NSString?

    @objc dynamic var identifier: NSString? { storedIdentifier }
    @objc dynamic var title: NSString? { storedTitle }
    @objc dynamic var detail: NSString? { storedDetail }

    override init() {
        storedIdentifier = nil
        storedTitle = nil
        storedDetail = nil
        super.init()
    }

    @objc(initWithIdentifier:title:detail:)
    init(identifier: NSString?, title: NSString?, detail: NSString?) {
        storedIdentifier = identifier.map { $0.copy() as! NSString }
        storedTitle = title.map { $0.copy() as! NSString }
        storedDetail = detail.map { $0.copy() as! NSString }
        super.init()
    }
}
