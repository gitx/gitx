//
//  PBFileChangesTableView.swift
//  GitX
//
//  Converted from PBFileChangesTableView.m
//

import AppKit

@MainActor
@objc(PBFileChangesTableView)
class PBFileChangesTableView: NSTableView {
    override func menu(for event: NSEvent) -> NSMenu? {
        guard delegate != nil else {
            return nil
        }

        let eventLocation = convert(event.locationInWindow, from: nil)
        let rowIndex = row(at: eventLocation)
        selectRowIndexes(IndexSet(integer: rowIndex), byExtendingSelection: true)
        return super.menu(for: event)
    }

    override func draggingSession(
        _ session: NSDraggingSession,
        sourceOperationMaskFor context: NSDraggingContext
    ) -> NSDragOperation {
        if context == .outsideApplication {
            return .copy
        }

        return .every
    }

    override var acceptsFirstResponder: Bool {
        numberOfRows > 0
    }
}
