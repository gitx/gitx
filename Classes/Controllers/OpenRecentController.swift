import AppKit

@objc(OpenRecentController)
@MainActor
class OpenRecentController: PBOpenRecentControllerCompatibility, NSTableViewDataSource, NSTableViewDelegate {
    @objc dynamic func show() {
        doSearch(self)
        window?.makeKeyAndOrderFront(self)
    }

    @objc dynamic func hide() {
        window?.orderOut(self)
    }

    @objc(doSearch:) dynamic func doSearch(_ sender: Any?) {
        pb_filterResults()
        pb_resultViewer?.reloadData()
    }

    override func awakeFromNib() {
        super.awakeFromNib()
        pb_resultViewer?.target = self
        pb_resultViewer?.doubleAction = #selector(tableDoubleClick(_:))
    }

    @objc(tableDoubleClick:) dynamic func tableDoubleClick(_ sender: Any?) {
        changeSelection(self)
        openSelectedResult()
        hide()
    }

    override func keyDown(with event: NSEvent) {
        let characters = event.charactersIgnoringModifiers as NSString?
        let key = (characters?.length ?? 0) > 0 ? characters!.character(at: 0) : 0
        guard key == 13 || key == 3 else {
            super.keyDown(with: event)
            return
        }
        openSelectedResult()
        hide()
    }

    @objc(reportFailureToOpen:) dynamic func reportFailureToOpen(_ error: NSError?) {
        if let error {
            NSDocumentController.shared.presentError(error)
        }
    }

    @objc(control:textView:doCommandBySelector:)
    dynamic func control(_ control: NSControl?, textView: NSTextView?, doCommandBy selector: Selector?) -> Bool {
        if selector == NSSelectorFromString("insertNewline:") {
            openSelectedResult()
            hide()
            return true
        }
        if selector == NSSelectorFromString("cancelOperation:") {
            hide()
            return true
        }
        if selector == NSSelectorFromString("moveUp:") || selector == NSSelectorFromString("moveDown:") {
            if pb_hasSelectedResult() {
                var index = pb_indexOfSelectedResult()
                if selector == NSSelectorFromString("moveUp:") {
                    if index > 0 {
                        index -= 1
                    }
                } else {
                    index = index &+ 1
                    let count = pb_currentResultsCount()
                    if index >= count {
                        index = count &- 1
                    }
                }
                pb_selectAndRevealResult(at: index)
            }
            return true
        }
        return false
    }

    func numberOfRows(in tableView: NSTableView) -> Int {
        Int(pb_currentResultsCount())
    }

    func tableViewSelectionDidChange(_ notification: Notification) {
        changeSelection(self)
    }

    @objc(changeSelection:) dynamic func changeSelection(_ sender: Any?) {
        let row = pb_resultViewer?.selectedRow ?? 0
        if row >= 0 && UInt(row) < pb_currentResultsCount() {
            pb_selectResult(at: UInt(row))
        } else {
            pb_clearSelectedResult()
        }
    }
}
