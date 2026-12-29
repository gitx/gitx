import Cocoa
import ObjectiveGit
import UniformTypeIdentifiers

@objc(PBRepositoryDocumentController)
class PBRepositoryDocumentController: NSDocumentController {
    // This method is overridden to configure the open panel to only allow
    // selection of directories
    override func beginOpenPanel(_ openPanel: NSOpenPanel, forTypes inTypes: [String]?, completionHandler: @escaping (Int) -> Void) {
        openPanel.canChooseFiles = true
        openPanel.canChooseDirectories = true
        if let gitType = UTType(filenameExtension: "git") {
            openPanel.allowedContentTypes = [gitType]
        }

        let response = openPanel.runModal()

        completionHandler(response.rawValue)
    }

    override func makeUntitledDocument(ofType typeName: String) throws -> NSDocument {
        let op = NSOpenPanel()

        op.canChooseFiles = false
        op.canChooseDirectories = true
        op.allowsMultipleSelection = false
        op.message = NSLocalizedString("Initialize a repository here:", comment: "Message at the top of the repository initialisation file selection dialogue box")
        op.title = NSLocalizedString("New Repository", comment: "Title of the repository initialisation file selection dialogue box")
        guard op.runModal() == .OK, let url = op.url else {
            throw NSError(domain: NSCocoaErrorDomain, code: NSUserCancelledError)
        }

        // Repo creation failed: the thrown error carries the reason, exactly
        // like the original's *outError plumbing.
        _ = try GTRepository.initializeEmpty(atFileURL: url, options: nil)

        return try PBGitRepositoryDocument(contentsOf: url, ofType: PBGitRepositoryDocumentType)
    }

    override func validateMenuItem(_ menuItem: NSMenuItem) -> Bool {
        if menuItem.action == #selector(newDocument(_:)) {
            return PBGitBinary.path() != nil
        }
        return true
    }
}