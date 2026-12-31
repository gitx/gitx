import AppKit

@MainActor
@objc(PBViewController)
class PBViewController: NSViewController {
    private weak var repositoryStorage: PBGitRepository?
    private weak var windowControllerStorage: PBGitWindowController?
    private var statusStorage: String?
    private var isBusyStorage = false
    private let propertyLock = NSLock()

    @objc dynamic var repository: PBGitRepository? {
        get { repositoryStorage }
        set { repositoryStorage = newValue }
    }
    @objc dynamic var windowController: PBGitWindowController? {
        propertyLock.withLock { windowControllerStorage }
    }
    @objc dynamic var status: String? {
        get { propertyLock.withLock { statusStorage } }
        set { propertyLock.withLock { statusStorage = newValue } }
    }
    @objc dynamic var isBusy: Bool {
        get { propertyLock.withLock { isBusyStorage } }
        set { propertyLock.withLock { isBusyStorage = newValue } }
    }

    private var hasViewLoaded = false

    @objc(initializeRepository:windowController:)
    func initialize(repository: PBGitRepository?, windowController: PBGitWindowController?) {
        repositoryStorage = repository
        propertyLock.withLock { windowControllerStorage = windowController }
    }

    @objc func closeView() {
        unbind(NSBindingName("repository"))
        if hasViewLoaded {
            view.removeFromSuperview()
        }
    }

    override func awakeFromNib() {
        hasViewLoaded = true
    }

    @objc func firstResponder() -> NSResponder? {
        nil
    }

    @IBAction func refresh(_ sender: Any?) {}

    @objc func updateView() {}
}
