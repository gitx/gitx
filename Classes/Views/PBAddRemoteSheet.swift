//
//  PBAddRemoteSheet.swift
//  GitX

import Cocoa

@objc(PBAddRemoteSheet)
class PBAddRemoteSheet: RJModalRepoSheet {
	@IBOutlet dynamic weak var remoteName: NSTextField!
	@IBOutlet dynamic weak var remoteURL: NSTextField!
	@IBOutlet dynamic weak var errorMessage: NSTextField!

	@objc dynamic var browseSheet: NSOpenPanel?

	@IBOutlet dynamic var browseAccessoryView: NSView!

	@objc(beginSheetWithWindowController:completionHandler:)
	class func beginSheet(withWindowController windowController: PBGitWindowController,
						  completionHandler handler: ((Any, NSApplication.ModalResponse) -> Void)?) {
		let sheet = PBAddRemoteSheet(windowNibName: "PBAddRemoteSheet", windowController: windowController)
		sheet.begin(completionHandler: handler)
	}

	override func begin(completionHandler handler: ((Any, NSApplication.ModalResponse) -> Void)?) {
		errorMessage?.stringValue = ""
		super.begin(completionHandler: handler)
	}

	@objc(browseFolders:)
	@IBAction func browseFolders(_ sender: Any?) {
		let browseSheet = NSOpenPanel()
		browseSheet.title = NSLocalizedString("Add remote", comment: "Title of sheet to enter data for a new remote")
		browseSheet.message = NSLocalizedString("Select a folder with a git repository", comment: "Title of sheet to enter data for a new remote")
		browseSheet.canChooseFiles = false
		browseSheet.canChooseDirectories = true
		browseSheet.allowsMultipleSelection = false
		browseSheet.canCreateDirectories = false
		browseSheet.accessoryView = browseAccessoryView

		self.browseSheet = browseSheet
		hide()
		guard let window = windowController.window else { return }
		browseSheet.beginSheetModal(for: window) { result in
			if result == .OK {
				self.remoteURL?.stringValue = browseSheet.directoryURL?.path ?? ""
			}
			self.show()
		}
	}

	@objc(addRemote:)
	@IBAction func addRemote(_ sender: Any?) {
		errorMessage?.stringValue = ""

		let name = remoteName?.stringValue ?? ""
		if name.isEmpty {
			errorMessage?.stringValue = NSLocalizedString("Remote name is required", comment: "Add Remote error message: missing name")
			return
		}

		guard repository.checkRefFormat("refs/remotes/" + name) else {
			errorMessage?.stringValue = NSLocalizedString("Invalid remote name", comment: "Add Remote error message: invalid name")
			return
		}

		let url = remoteURL?.stringValue ?? ""
		if url.isEmpty {
			errorMessage?.stringValue = NSLocalizedString("Remote URL is required", comment: "Add Remote error message: missing URL")
			return
		}

		accept(sender)
	}

	@objc(showHideHiddenFiles:)
	@IBAction func showHideHiddenFiles(_ sender: Any?) {
		browseSheet?.showsHiddenFiles = (sender as? NSButton)?.state == .on
	}

	override func cancelOperation(_ sender: Any?) {
		cancel(sender)
	}
}