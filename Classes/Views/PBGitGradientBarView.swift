import AppKit

@MainActor
@objc(PBGitGradientBarView)
final class PBGitGradientBarView: NSView {
    private var gradient: NSGradient?

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        setTopShade(1, bottomShade: 0)
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    override func draw(_ dirtyRect: NSRect) {
        guard !NSApp.isDarkMode() else { return }
        gradient?.draw(in: bounds, angle: 90)
    }

    @objc(setTopColor:bottomColor:)
    func setTopColor(_ topColor: NSColor?, bottomColor: NSColor?) {
        guard let topColor, let bottomColor else { return }

        gradient = NSGradient(starting: bottomColor, ending: topColor)
        needsDisplay = true
    }

    @objc(setTopShade:bottomShade:)
    func setTopShade(_ topShade: Float, bottomShade: Float) {
        let topColor = NSColor(calibratedWhite: CGFloat(topShade), alpha: 1)
        let bottomColor = NSColor(calibratedWhite: CGFloat(bottomShade), alpha: 1)
        setTopColor(topColor, bottomColor: bottomColor)
    }
}
