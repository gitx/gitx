//
//  PBEasyFS.swift
//  GitX
//
//  Converted from PBEasyFS.m
//

import Cocoa
import Darwin

@objc(PBEasyFS)
final class PBEasyFS: NSObject {
    @objc(tmpDirWithPrefix:)
    class func tmpDir(withPrefix path: String) -> String? {
        let template = (NSTemporaryDirectory() + path + ".XXXXXX") as NSString
        guard let buffer = strdup(template.fileSystemRepresentation) else {
            return nil
        }
        defer { free(buffer) }

        guard let directory = mkdtemp(buffer) else {
            return nil
        }
        return String(validatingUTF8: directory)
    }
}
