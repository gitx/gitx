import AppKit

@MainActor
@objc(PBSidebarTableViewCell)
class PBSidebarTableViewCell: NSTableCellView {
    @IBOutlet private weak var checkedOutImageView: NSImageView?

    @objc(isCheckedOut) dynamic var isCheckedOut = false {
        didSet { updateCheckmarkImage() }
    }

    @objc(isLocked) dynamic var isLocked = false {
        didSet { updateCheckmarkImage() }
    }

    @objc(isUnavailable) dynamic var isUnavailable = false {
        didSet {
            textField?.textColor = isUnavailable ? .tertiaryLabelColor : .labelColor
            imageView?.alphaValue = isUnavailable ? 0.5 : 1
            checkedOutImageView?.alphaValue = imageView?.alphaValue ?? 0
        }
    }

    override var backgroundStyle: NSView.BackgroundStyle {
        didSet { updateCheckmarkImage() }
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()

        let center = NotificationCenter.default
        center.removeObserver(self, name: NSWindow.didBecomeMainNotification, object: nil)
        center.removeObserver(self, name: NSWindow.didResignMainNotification, object: nil)
        if let window {
            center.addObserver(self, selector: #selector(windowMainStateDidChange(_:)),
                               name: NSWindow.didBecomeMainNotification, object: window)
            center.addObserver(self, selector: #selector(windowMainStateDidChange(_:)),
                               name: NSWindow.didResignMainNotification, object: window)
        }
        updateCheckmarkImage()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    @objc private func windowMainStateDidChange(_ notification: Notification) {
        updateCheckmarkImage()
    }

    private func updateCheckmarkImage() {
        if isCheckedOut {
            checkedOutImageView?.image = PBSourceViewBadge.checkedOutBadge(for: self)
            checkedOutImageView?.contentTintColor = nil
            checkedOutImageView?.isHidden = false
        } else if isLocked {
            checkedOutImageView?.image = NSImage(
                systemSymbolName: "lock.fill",
                accessibilityDescription: NSLocalizedString(
                    "Locked", comment: "Accessibility description of the lock on a locked worktree's sidebar row"
                )
            )
            checkedOutImageView?.contentTintColor = PBSourceViewBadge.badgeColor(for: self)
            checkedOutImageView?.isHidden = false
        } else {
            checkedOutImageView?.image = nil
            checkedOutImageView?.contentTintColor = nil
            checkedOutImageView?.isHidden = true
        }
    }
}
