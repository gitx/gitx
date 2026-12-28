//
//  NSOutlineViewExt.swift
//  GitX
//
//  Converted from NSOutlineViewExt.m
//

import AppKit

extension NSOutlineView {
    @objc(PBExpandItem:expandParents:)
    func pbExpandItem(_ item: Any?, expandParents: Bool) {
        var current = item
        var parents: [Any] = []

        while let item = current {
            parents.insert(item, at: 0)
            current = (item as AnyObject)
                .perform(NSSelectorFromString("parent"))?
                .takeUnretainedValue()
        }

        for parent in parents {
            expandItem(parent)
        }
    }
}
