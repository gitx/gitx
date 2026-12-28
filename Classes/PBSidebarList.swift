import AppKit

@MainActor
@objc(PBSidebarList)
final class PBSidebarList: NSOutlineView {
    override func menu(for event: NSEvent) -> NSMenu? {
        _ = super.menu(for: event)

        let point = convert(event.locationInWindow, from: nil)
        let row = row(at: point)
        let controller = delegate as? PBGitSidebarController

        return controller?.menu(forRow: row)
    }
}
