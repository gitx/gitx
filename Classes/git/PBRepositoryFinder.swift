import Foundation
import ObjectiveGit

@objc(PBRepositoryFinder)
final class PBRepositoryFinder: NSObject {
    @objc(workDirForURL:)
    class func workDir(for fileURL: URL?) -> URL? {
        guard let fileURL, fileURL.isFileURL else { return nil }

        var repository: OpaquePointer?
        git_repository_open_ext(&repository, fileURL.path, GIT_REPOSITORY_OPEN_CROSS_FS.rawValue, nil)
        guard let repository else { return nil }
        defer { git_repository_free(repository) }

        guard let workdir = git_repository_workdir(repository),
              let path = String(validatingUTF8: workdir) else { return nil }
        return URL(fileURLWithPath: path)
    }

    @objc(gitDirForURL:)
    class func gitDir(for fileURL: URL?) -> URL? {
        guard let fileURL, fileURL.isFileURL else { return nil }

        var buffer = git_buf()
        defer { git_buf_dispose(&buffer) }
        let result = git_repository_discover(&buffer, fileURL.path, Int32(GIT_REPOSITORY_OPEN_CROSS_FS.rawValue), nil)
        guard result == 0, let bytes = buffer.ptr,
              let path = String(data: Data(bytes: bytes, count: buffer.size), encoding: .utf8),
              !path.isEmpty else { return nil }

        var isDirectory: ObjCBool = false
        guard FileManager.default.fileExists(atPath: path, isDirectory: &isDirectory),
              isDirectory.boolValue else { return nil }
        return URL(fileURLWithPath: path, isDirectory: true)
    }

    @objc(fileURLForURL:)
    class func fileURL(for inputURL: URL?) -> URL? {
        guard let gitDir = gitDir(for: inputURL) else { return nil }
        return workDir(for: inputURL) ?? gitDir
    }
}
