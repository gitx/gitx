//
//  PBUnsortableTableHeader.swift
//  GitX
//
//  Converted from PBUnsortableTableHeader.m
//

import AppKit

@MainActor
@objc(PBUnsortableTableHeader)
class PBUnsortableTableHeader: NSTableHeaderView {
    @IBOutlet var controller: NSArrayController?

    private var clickCount = 0
    private var columnIndex = 0

    @objc(handleClickOnColumn:)
    func handleClick(onColumn clickedColumn: Int) -> Bool {
        if clickedColumn != columnIndex {
            clickCount = 1
            columnIndex = clickedColumn
            return false
        }

        clickCount += 1
        guard clickCount == 3 else {
            return false
        }

        clickCount = 0
        controller?.sortDescriptors = []
        controller?.rearrangeObjects()
        return true
    }

    override func mouseDown(with event: NSEvent) {
        let window = self.window
        let location = convert(
            window?.mouseLocationOutsideOfEventStream ?? .zero,
            from: window?.contentView
        )
        let clickedColumn = column(at: location)

        if handleClick(onColumn: clickedColumn) {
            return
        }

        super.mouseDown(with: event)
    }
}
