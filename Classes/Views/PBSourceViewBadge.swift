import AppKit

@MainActor
@objc(PBSourceViewBadge)
final class PBSourceViewBadge: NSObject {
    @objc(badgeHighlightColor)
    static func badgeHighlightColor() -> NSColor {
        NSColor(calibratedHue: 0.612, saturation: 0.275, brightness: 0.735, alpha: 1)
    }

    @objc(badgeBackgroundColor)
    static func badgeBackgroundColor() -> NSColor {
        NSColor(calibratedWhite: 0.52, alpha: 1)
    }

    @objc(badgeColorForCell:)
    static func badgeColor(for cell: NSTableCellView) -> NSColor {
        if cell.backgroundStyle == .emphasized {
            return .white
        }

        return cell.window?.isMainWindow == true ? badgeHighlightColor() : badgeBackgroundColor()
    }

    @objc(badgeTextColorForCell:)
    static func badgeTextColor(for cell: NSTableCellView) -> NSColor {
        guard cell.backgroundStyle == .emphasized else { return .white }
        return cell.window?.isMainWindow == true ? badgeHighlightColor() : badgeBackgroundColor()
    }

    @objc(badgeTextIsKnockedOutForCell:)
    static func badgeTextIsKnockedOut(for cell: NSTableCellView) -> Bool {
        cell.backgroundStyle != .emphasized && cell.window?.isMainWindow != true
    }

    private static func badgeTextAttributes() -> [NSAttributedString.Key: Any] {
        let centerStyle = NSMutableParagraphStyle()
        centerStyle.alignment = .center

        return [
            .font: NSFont.boldSystemFont(ofSize: NSFont.systemFontSize - 2),
            .paragraphStyle: centerStyle
        ]
    }

    @objc(badge:forCell:)
    private static func badge(_ badge: String, forCell cell: NSTableCellView) -> NSImage {
        let badgeColor = badgeColor(for: cell)
        let textColor = badgeTextColor(for: cell)
        var attributes = badgeTextAttributes()
        attributes[.foregroundColor] = textColor
        let badgeString = NSAttributedString(string: badge, attributes: attributes)

        let imageHeight = ceil(badgeString.size().height)
        let radius = ceil(imageHeight / 4) * 2
        let minWidth = ceil(radius * 2.5)

        var imageWidth = ceil(badgeString.size().width + radius)
        if imageWidth < minWidth {
            imageWidth = minWidth
        }

        let badgeRect = NSRect(x: 0, y: 0, width: imageWidth, height: imageHeight)
        let badgePath = NSBezierPath(roundedRect: badgeRect, xRadius: radius, yRadius: radius)
        let badgeImage = NSImage(size: badgeRect.size)
        badgeImage.lockFocus()

        badgeColor.set()
        badgePath.fill()

        if badgeTextIsKnockedOut(for: cell) {
            NSGraphicsContext.current?.compositingOperation = .destinationOut
        }

        badgeString.draw(in: badgeRect)
        badgeImage.unlockFocus()
        return badgeImage
    }

    @objc(checkedOutBadgeForCell:)
    static func checkedOutBadge(for cell: NSTableCellView) -> NSImage {
        badge("✔", forCell: cell)
    }

    @objc(numericBadge:forCell:)
    static func numericBadge(_ number: Int, forCell cell: NSTableCellView) -> NSImage {
        badge(String(format: "%ld", number), forCell: cell)
    }
}
