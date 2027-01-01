import AppKit

@MainActor
@objc(PBQLOutlineView)
class PBQLOutlineView: NSOutlineView {
    @IBOutlet dynamic weak var controller: PBGitHistoryController?

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        perform(#selector(setter: NSOutlineView.dataSource), with: self)
        registerForDraggedTypes([.filePromise])
    }

    override func draggingSession(_ session: NSDraggingSession,
                                  sourceOperationMaskFor context: NSDraggingContext) -> NSDragOperation {
        .copy
    }

    override func keyDown(with event: NSEvent) {
        if event.characters == " " {
            controller?.toggleQLPreviewPanel(self)
            return
        }
        super.keyDown(with: event)
    }

    @objc(outlineView:isItemExpandable:)
    func outlineView(_ outlineView: NSOutlineView, isItemExpandable item: Any) -> Bool {
        false
    }

    @objc(outlineView:numberOfChildrenOfItem:)
    func outlineView(_ outlineView: NSOutlineView, numberOfChildrenOfItem item: Any?) -> Int {
        0
    }

    @objc(outlineView:child:ofItem:)
    func outlineView(_ outlineView: NSOutlineView, child index: Int, ofItem item: Any?) -> Any? {
        nil
    }

    @objc(outlineView:objectValueForTableColumn:byItem:)
    func outlineView(_ outlineView: NSOutlineView, objectValueFor column: NSTableColumn?, byItem item: Any?) -> Any? {
        nil
    }
}
