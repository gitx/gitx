import AppKit

@objc(DBPrefsWindowLayout)
class DBPrefsWindowLayout: NSObject {
    @objc(frameForWindow:content:viewHeight:width:top:)
    static func frame(window: NSRect, content: NSRect, viewHeight: CGFloat, width: CGFloat, top: CGFloat) -> NSRect {
        var result = window
        let decorationHeight = NSHeight(window) - NSHeight(content)
        result.size.height = viewHeight + decorationHeight
        result.size.width = width
        result.origin.y = top - NSHeight(result)
        return result
    }
}
