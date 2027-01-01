import AppKit

@objc(PBHistorySearchController)
@MainActor
class PBHistorySearchControllerSwift: PBHistorySearchControllerCompatibility {
    @objc(isRowInSearchResults:)
    dynamic func isRow(inSearchResults row: Int) -> Bool {
        pb_containsResult(UInt(bitPattern: row))
    }

    @objc(hasSearchResults)
    dynamic func hasSearchResults() -> Bool {
        pb_resultCount() > 0
    }

    @objc(selectSearchMode:)
    dynamic func selectSearchMode(_ sender: AnyObject?) {
        searchMode = PBSearchModeForInteger(PBHistorySearchSenderTag(sender))
        updateSearch(self)
    }

    @objc(selectNextResult)
    dynamic func selectNextResult() {
        selectNextResult(inDirection: 1)
    }

    @objc(selectPreviousResult)
    dynamic func selectPreviousResult() {
        selectNextResult(inDirection: -1)
    }

    @objc(selectNextResultInDirection:)
    dynamic func selectNextResult(inDirection direction: Int) {
        guard pb_resultCount() > 0 else { return }
        let selectedRow = pb_selectedRow()
        if selectedRow == UInt(NSNotFound) {
            select(pb_firstResult())
            return
        }
        var index = direction == 1 ? pb_result(after: selectedRow) : pb_result(before: selectedRow)
        if index == UInt(NSNotFound) {
            index = direction == 1 ? pb_firstResult() : pb_lastResult()
            showSearchRewindPanelReverse(direction != 1)
        }
        select(index)
    }

    @IBAction @objc(stepperPressed:)
    dynamic func stepperPressed(_ sender: AnyObject?) {
        if PBHistorySearchSelectedSegment(sender) == 0 {
            selectPreviousResult()
        } else {
            selectNextResult()
        }
    }

    @IBAction @objc(updateSearch:)
    dynamic func updateSearch(_ sender: Any?) {
        if searchMode == .basic {
            startBasicSearch()
        } else {
            startBackgroundSearch()
        }
    }

    @objc(setHistorySearch:mode:)
    dynamic func setHistorySearch(_ searchString: NSString?, mode: PBHistorySearchMode) {
        guard let searchString, !searchString.isEqual(to: "") else { return }
        searchMode = mode
        pb_setSearchStringAndClick(searchString)
    }
}
