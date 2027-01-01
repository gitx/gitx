import Cocoa

@objc(PBServicesController)
@MainActor
class PBServicesController: NSObject {
    @objc(completeSHA1For:error:)
    dynamic func completeSHA1(for sha: String?, error: AutoreleasingUnsafeMutablePointer<NSString?>?) -> String? {
        for document in NSApplication.shared.orderedDocuments {
            let repository = (document as! PBGitRepositoryDocument).repository
            if let sha, let result = try? repository?.outputOfTask(withArguments: [
                "log", "-1", "--pretty=format:%h (%s)", sha
            ]) {
                return result
            }
        }
        error?.pointee = "Unable to resolve SHA in opened repositories"
        return nil
    }

    @objc(runNameRevFor:error:)
    dynamic func runNameRev(for text: String?, error: AutoreleasingUnsafeMutablePointer<NSString?>?) -> String? {
        guard let document = NSApplication.shared.orderedDocuments.first else { return text }
        let repository = (document as! PBGitRepositoryDocument).repository
        if let task = repository?.task(withArguments: []) {
            task.standardInputData = text?.data(using: .utf8)
            do {
                try task.launch()
                return task.standardOutputString()
            } catch {
                PBLogErrorImpl("-[PBServicesController runNameRevFor:error:]", error as NSError)
            }
        }
        error?.pointee = "Unable to resolve SHA in opened repositories"
        return nil
    }

    @objc(completeSha:userData:error:)
    dynamic func completeSha(_ pasteboard: NSPasteboard, userData: String?,
                             error: AutoreleasingUnsafeMutablePointer<NSString?>) {
        guard pasteboard.types?.contains(.string) == true else {
            error.pointee = "Could not get data"
            return
        }

        let input = pasteboard.string(forType: .string)
        let result: String?
        if let input, !input.contains(" ") {
            result = completeSHA1(for: input, error: error)
        } else {
            result = runNameRev(for: input, error: error)
        }
        guard let result else { return }
        pasteboard.declareTypes([.string], owner: nil)
        pasteboard.setString(result, forType: .string)
    }
}
