import AppKit

@objc(PBGitSidebarController)
@MainActor
class PBGitSidebarControllerSwift: PBGitSidebarControllerCompatibility {
    @objc(reloadPreservingSelection)
    dynamic func reloadPreservingSelection() {
        let selectedItem = pb_currentSelectedItem()
        pb_reloadOutline()
        let row = pb_row(forItem: selectedItem)
        guard row != -1 else { return }
        pb_setRestoringSelection(true)
        pb_selectRow(row)
        pb_setRestoringSelection(false)
    }

    @objc(selectAndRevealRef:)
    dynamic func selectAndRevealRef(_ ref: AnyObject?) {
        guard let item = pb_item(forRef: ref) else { return }
        pb_expandItem(item)
        let row = pb_row(forItem: item)
        guard row != -1 else { return }
        let keepHistory = pb_shouldKeepHistory(forRef: ref)
        pb_setRestoringSelection(keepHistory)
        pb_selectRow(row)
        pb_setRestoringSelection(false)
        pb_scrollRow(row)
        if keepHistory {
            pb_logKeepingHistory(ofRef: ref)
            updateActionMenu()
            updateRemoteControls()
        } else {
            pb_showHistory(ofItem: item)
        }
    }

    @objc(outlineView:isGroupItem:)
    dynamic func outlineView(_ view: Any?, isGroupItem item: AnyObject?) -> Bool {
        PBSidebarIsGroupItem(item)
    }

    @objc(outlineView:shouldSelectItem:)
    dynamic func outlineView(_ view: Any?, shouldSelectItem item: AnyObject?) -> Bool {
        !PBSidebarIsGroupItem(item)
    }

    @objc(outlineView:shouldShowOutlineCellForItem:)
    dynamic func outlineView(_ view: Any?, shouldShowOutlineCellForItem item: AnyObject?) -> Bool {
        !PBSidebarIsUncollapsible(item)
    }

    @objc(outlineView:child:ofItem:)
    dynamic func outlineView(_ view: Any?, child index: Int, ofItem item: AnyObject?) -> NSObject? {
        guard let item else { return pb_rootChild(index) }
        return PBSidebarChildAtIndex(item, index)
    }

    @objc(outlineView:isItemExpandable:)
    dynamic func outlineView(_ view: Any?, isItemExpandable item: AnyObject?) -> Bool {
        PBSidebarChildCount(item) > 0
    }

    @objc(outlineView:numberOfChildrenOfItem:)
    dynamic func outlineView(_ view: Any?, numberOfChildrenOfItem item: AnyObject?) -> Int {
        guard let item else { return pb_rootCount() }
        return PBSidebarChildCount(item)
    }

    @objc(outlineView:objectValueForTableColumn:byItem:)
    dynamic func outlineView(_ view: Any?, objectValueForTableColumn column: Any?, byItem item: AnyObject?) -> NSObject? {
        PBSidebarItemTitle(item)
    }
}
