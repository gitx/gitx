import AppKit

@objc(GLFileViewSplitLayout)
final class GLFileViewSplitLayout: NSObject {
    @objc(leftFrame:containerSize:dividerThickness:minimumRightWidth:)
    static func leftFrame(_ frame: NSRect, containerSize: NSSize, dividerThickness: CGFloat,
                          minimumRightWidth: CGFloat) -> NSRect {
        var result = frame
        result.size.height = containerSize.height
        if containerSize.width - result.width - dividerThickness < minimumRightWidth {
            result.size.width = containerSize.width - minimumRightWidth - dividerThickness
        }
        return result
    }

    @objc(rightFrame:containerSize:leftWidth:dividerThickness:)
    static func rightFrame(_ frame: NSRect, containerSize: NSSize, leftWidth: CGFloat,
                           dividerThickness: CGFloat) -> NSRect {
        var result = frame
        result.origin.x = leftWidth + dividerThickness
        result.size.width = containerSize.width - result.origin.x
        result.size.height = containerSize.height
        return result
    }
}
