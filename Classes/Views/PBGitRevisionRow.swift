import AppKit

@MainActor
@objc(PBGitRevisionRow)
class PBGitRevisionRow: NSTableRowView {
    @objc dynamic weak var controller: PBGitHistoryController?

    @objc(searchResultHighlightColorForRow:)
    dynamic func searchResultHighlightColor(forRow rowIndex: Int) -> NSColor {
        if isSelected {
            if window?.isKeyWindow == true {
                if window?.firstResponder === controller?.commitList {
                    return .selectedContentBackgroundColor
                }
                return .selectedControlColor
            }
            return .unemphasizedSelectedContentBackgroundColor
        }

        return NSColor(calibratedRed: CGFloat(Float(0.751)),
                       green: CGFloat(Float(0.831)),
                       blue: CGFloat(Float(0.943)),
                       alpha: CGFloat(Float(0.800)))
    }

    @objc(searchResultHighlightStrokeColorForRow:)
    dynamic func searchResultHighlightStrokeColor(forRow rowIndex: Int) -> NSColor {
        NSColor(calibratedWhite: 0, alpha: CGFloat(isSelected ? Float(0.30) : Float(0.05)))
    }

    override func drawSelection(in dirtyRect: NSRect) {
        let position = controller?.commitList?.row(for: self) ?? 0
        if controller?.searchController?.isRow(inSearchResults: position) == true {
            return
        }
        super.drawSelection(in: dirtyRect)
    }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        let position = controller?.commitList?.row(for: self) ?? 0
        if controller?.searchController?.isRow(inSearchResults: position) == true {
            let highlightRect = bounds.insetBy(dx: 1, dy: 1)
            let radius = highlightRect.height / 2
            let highlightPath = NSBezierPath(roundedRect: highlightRect, xRadius: radius, yRadius: radius)
            searchResultHighlightColor(forRow: position).set()
            highlightPath.fill()
            searchResultHighlightStrokeColor(forRow: position).set()
            highlightPath.stroke()
        }
    }
}
