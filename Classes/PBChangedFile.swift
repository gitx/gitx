//
//  PBChangedFile.swift
//  GitX
//
//  Converted from PBChangedFile.m
//

import AppKit

private let pbChangedFileStatusNew: Int32 = 0
private let pbChangedFileStatusDeleted: Int32 = 2

@objc(PBChangedFile)
class PBChangedFile: NSObject {
    @objc var path: String
    @objc var status: Int32 = 0
    @objc var hasStagedChanges = false
    @objc var hasUnstagedChanges = false
    @objc var commitBlobSHA: String?
    @objc var commitBlobMode: String?

    @objc(initWithPath:)
    init(path: String) {
        self.path = path
        super.init()
    }

    @objc var icon: NSImage? {
        let filename: String
        switch status {
        case pbChangedFileStatusNew:
            filename = "new_file"
        case pbChangedFileStatusDeleted:
            filename = "deleted_file"
        default:
            filename = "empty_file"
        }
        return NSImage(named: NSImage.Name(filename))
    }

    @objc var indexInfo: String {
        guard status == pbChangedFileStatusNew || commitBlobSHA != nil else {
            NSException(
                name: .internalInconsistencyException,
                reason: "File is not new, but doesn't have an index entry!",
                userInfo: nil
            ).raise()
            fatalError("NSException.raise() always throws")
        }

        guard let commitBlobSHA else {
            return "0 0000000000000000000000000000000000000000\t\(path)\0"
        }

        return "\(commitBlobMode ?? "(null)") \(commitBlobSHA)\t\(path)\0"
    }

    @objc(isSelectorExcludedFromWebScript:)
    override class func isSelectorExcluded(fromWebScript selector: Selector!) -> Bool {
        false
    }

    @objc(isKeyExcludedFromWebScript:)
    override class func isKeyExcluded(fromWebScript name: UnsafePointer<CChar>!) -> Bool {
        false
    }
}
