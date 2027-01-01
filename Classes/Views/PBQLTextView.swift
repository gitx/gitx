//
//  PBQLTextView.swift
//  GitX
//
//  Converted from PBQLTextView.m
//

import AppKit

@MainActor
@objc(PBQLTextView)
class PBQLTextView: NSTextView {
    @IBOutlet weak var controller: PBGitHistoryController?

    override func keyDown(with event: NSEvent) {
        if event.characters == " " {
            controller?.toggleQLPreviewPanel(self)
            return
        }

        super.keyDown(with: event)
    }
}
