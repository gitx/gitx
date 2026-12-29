//
//  PBOpenShallowRepositoryErrorRecoveryAttempter.swift
//  GitX

import Foundation

@objc(PBOpenShallowRepositoryErrorRecoveryAttempter)
class PBOpenShallowRepositoryErrorRecoveryAttempter: NSObject {
	private var workingDirectory: URL?

	@objc(initWithURL:)
	init(url: URL?) {
		super.init()
		workingDirectory = url
	}

	override func attemptRecovery(fromError error: any Error, optionIndex: Int) -> Bool {
		if optionIndex == 1 {
			let unshallowCommand = "echo 'Please re-open the repository in GitX once unshallowing has finished.'; git fetch --unshallow"
			PBTerminalUtil.runCommand(unshallowCommand, inDirectory: workingDirectory)
			return false
		}
		return false
	}

	@objc(errorDialogButtonNames)
	class func errorDialogButtonNames() -> [String] {
		return [
			NSLocalizedString("OK", comment: "OK"),
			NSLocalizedString("Run command in Terminal", comment: "Button to run unshallow command in Terminal"),
		]
	}
}
