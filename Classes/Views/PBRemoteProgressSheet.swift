import AppKit

@MainActor
@objc(PBRemoteProgressSheet)
class PBRemoteProgressSheet: RJModalRepoSheet {
    @IBOutlet dynamic weak var descriptionField: NSTextField?
    @IBOutlet dynamic weak var progressIndicator: NSProgressIndicator?
    @objc dynamic var title: NSString?
    @objc dynamic var progressDescription: NSString?

    @objc(initWithTitle:description:windowController:)
    convenience init(title: NSString?, description: NSString?, windowController controller: PBGitWindowController?) {
        if let controller {
            self.init(windowNibName: "PBRemoteProgressSheet", windowController: controller)
        } else {
            self.init(windowNibName: "PBRemoteProgressSheet")
        }
        self.title = title
        progressDescription = description
    }

    override func awakeFromNib() {
        _ = window
        if let descriptionField {
            let originalFrame = descriptionField.frame
            PBRemoteProgressSheetSetDescription(descriptionField, progressDescription as String?)
            var boundingSize = originalFrame.size
            boundingSize.height = 0
            let boundingRect = descriptionField.attributedStringValue.boundingRect(
                with: boundingSize, options: .usesLineFragmentOrigin
            )
            let heightDelta = boundingRect.height - originalFrame.height
            if heightDelta > 0, let window {
                var windowFrame = window.frame
                windowFrame.size.height += heightDelta
                window.setFrame(windowFrame, display: false)
            }
        }
        progressIndicator?.startAnimation(nil)
    }
}
