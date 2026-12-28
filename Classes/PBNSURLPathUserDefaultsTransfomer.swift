//
//  PBNSURLPathUserDefaultsTransfomer.swift
//  GitX
//
//  Converted from PBNSURLPathUserDefaultsTransfomer.m
//

import Foundation

@objc(PBNSURLPathUserDefaultsTransfomer)
final class PBNSURLPathUserDefaultsTransfomer: ValueTransformer {
    override class func transformedValueClass() -> AnyClass {
        NSURL.self
    }

    override class func allowsReverseTransformation() -> Bool {
        true
    }

    override func transformedValue(_ value: Any?) -> Any? {
        guard let value else {
            return nil
        }
        guard let path = value as? String else {
            return nil
        }

        let baseURL = URL(string: "file://localhost/")!
        return URL(string: path, relativeTo: baseURL)
    }

    override func reverseTransformedValue(_ value: Any?) -> Any? {
        guard let value else {
            return nil
        }
        return (value as? URL)?.path
    }
}
