//
//  NSSplitView+GitX.swift
//  GitX
//
//  Converted from NSSplitView+GitX.m
//

import AppKit

extension NSSplitView {
    @objc(pb_restoreAutosavedPositions)
    func pb_restoreAutosavedPositions() {
        let name = autosaveName ?? "(null)"
        let key = "NSSplitView Subview Frames \(name)"
        guard let savedValue = UserDefaults.standard.object(forKey: key) else { return }
        guard let subviewFrames = savedValue as? [String] else {
            preconditionFailure("Saved NSSplitView frames must be an array of strings")
        }

        for (index, frameString) in subviewFrames.enumerated() {
            guard index < subviews.count else { continue }

            let components = frameString.components(separatedBy: ", ")
            let hidden = (components[4] as NSString).boolValue
            let subview = subviews[index]

            subview.isHidden = hidden

            if isVertical {
                let width = CGFloat((components[2] as NSString).floatValue)
                subview.setFrameSize(NSSize(width: width, height: subview.frame.size.height))
            } else {
                let height = CGFloat((components[3] as NSString).floatValue)
                subview.setFrameSize(NSSize(width: subview.frame.size.width, height: height))
            }
        }
    }
}
