import AppKit

@MainActor
@objc(PBCommitMessageView)
class PBCommitMessageView: GitXTextView {
    @objc dynamic weak var repository: PBGitRepository?

    override func awakeFromNib() {
        super.awakeFromNib()
        PBCommitMessageViewObservePreferences(self)
    }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)

        if PBGitDefaults.commitMessageViewHasVerticalLine() {
            let characterWidth = (" " as NSString).size(withAttributes: typingAttributes).width
            let padding = textContainer?.lineFragmentPadding ?? 0
            let height = bounds.size.height

            NSColor.lightGray.set()
            NSRect(x: padding + characterWidth * CGFloat(PBGitDefaults.commitMessageViewVerticalLineLength()),
                   y: 0, width: 1, height: height).fill()

            NSColor.darkGray.set()
            NSRect(x: padding + characterWidth * CGFloat(PBGitDefaults.commitMessageViewVerticalBodyLineLength()),
                   y: 0, width: 1, height: height).fill()
        }
    }
}
