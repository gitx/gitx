//
//  PBGitRefLabelColors.swift
//  GitX
//
//  Converted from PBGitRefLabelColors.m
//

import AppKit

@objc(PBGitRefLabelColors)
final class PBGitRefLabelColors: NSObject {
    @objc(CSSColors)
    class func cssColors() -> [String: String] {
        [
            "head": "#9ae284",
            "remote": "#a2cfef",
            "tag": "#fced6f",
            "worktree": "#8fe0d5",
            "currentBranch": "#fca64f",
        ]
    }

    @objc(colorForRefType:)
    class func color(forRefType type: String?) -> NSColor {
        color(named: type ?? "")
    }

    @objc(currentBranchColor)
    class func currentBranchColor() -> NSColor {
        color(named: "currentBranch")
    }

    @objc(worktreeBranchColor)
    class func worktreeBranchColor() -> NSColor {
        color(named: "worktree")
    }

    private static func color(named name: String) -> NSColor {
        guard let hex = cssColors()[name] else {
            return .yellow
        }

        let scanner = Scanner(string: String(hex.dropFirst()))
        var value: UInt32 = 0
        _ = scanner.scanHexInt32(&value)

        return NSColor(
            calibratedRed: CGFloat((value >> 16) & 0xff) / 255.0,
            green: CGFloat((value >> 8) & 0xff) / 255.0,
            blue: CGFloat(value & 0xff) / 255.0,
            alpha: 1.0)
    }
}
