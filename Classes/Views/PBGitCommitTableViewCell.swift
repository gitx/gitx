//
//  PBGitCommitTableViewCell.swift
//  GitX
//
//  Converted from PBGitCommitTableViewCell.m
//

import AppKit

@MainActor
@objc(PBGitCommitTableViewCell)
class PBGitCommitTableViewCell: NSTableCellView {
    override var backgroundStyle: NSView.BackgroundStyle {
        get {
            super.backgroundStyle
        }
        set {
            switch newValue {
            case .emphasized:
                textField?.textColor = .white
            default:
                textField?.textColor = .labelColor
            }

            super.backgroundStyle = newValue
        }
    }
}
