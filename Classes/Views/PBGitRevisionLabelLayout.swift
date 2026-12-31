import AppKit

@objc(PBGitRevisionLabelLayout)
final class PBGitRevisionLabelLayout: NSObject {
    @objc(rectForTextSize:bounds:previousRect:)
    static func rect(forTextSize textSize: NSSize, bounds: NSRect, previousRect: NSRect) -> NSRect {
        var rect = previousRect
        rect.size.width = textSize.width + 8
        rect.size.height = textSize.height
        rect.origin.y = bounds.origin.y + (bounds.height - rect.height) / 2
        return rect
    }

    @objc(textRectForTextSize:inRect:)
    static func textRect(forTextSize textSize: NSSize, in rect: NSRect) -> NSRect {
        var textRect = rect
        textRect.origin.y += (rect.height - textSize.height) / 2 - 1
        textRect.size.height = textSize.height
        return textRect
    }
}
