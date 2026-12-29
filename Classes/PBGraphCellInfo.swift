//
//  PBGraphCellInfo.swift
//  GitX
//
//  Created by Pieter de Bie on 27-08-08.
//  Copyright 2008 __MyCompanyName__. All rights reserved.
//

import Foundation

@objc(PBGraphCellInfo)
class PBGraphCellInfo: NSObject {
	private var lineStorage: UnsafeMutablePointer<PBGitGraphLine>?

	@objc var nLines: Int = 0
	@objc var position: Int = 0
	@objc var numColumns: Int = 0
	@objc var sign: Int8 = 0

	@objc var lines: UnsafeMutablePointer<PBGitGraphLine>? {
		get {
			return lineStorage
		}
		set {
			free(lineStorage)
			lineStorage = newValue
		}
	}

	@objc(initWithPosition:andLines:)
	init(position p: Int, andLines l: UnsafeMutablePointer<PBGitGraphLine>?) {
		super.init()
		position = p
		lineStorage = l
	}

	override var description: String {
		return debugDescription
	}

	override var debugDescription: String {
		let desc = NSMutableString(string: String(format: "<%@: %p position: %ld numColumns: %ld nLines: %ld sign: '%c'>",
												  NSStringFromClass(object_getClass(self)!),
												  unsafeBitCast(self, to: UInt.self),
												  position, numColumns, nLines, sign))
		for lineIndex in 0..<nLines {
			let line = lineStorage![lineIndex]
			desc.append(String(format: "\n\t<upper: %d from: %d to: %d colorIndex: %d>",
							   CInt(line.upper), CInt(line.from), CInt(line.to), CInt(line.colorIndex)))
		}
		return desc as String
	}

	deinit {
		free(lineStorage)
	}
}
