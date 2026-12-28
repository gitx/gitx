//
//  GitXCommitCopier.swift
//  GitX
//
//  Converted from GitXCommitCopier.m
//

import AppKit

@objc(GitXCommitCopier)
final class GitXCommitCopier: ValueTransformer {
    @objc(toFullSHA:)
    class func toFullSHA(_ commits: [PBGitCommit]) -> String {
        transformedCommits(commits, separator: "\n") { $0.sha }
    }

    @objc(toShortName:)
    class func toShortName(_ commits: [PBGitCommit]) -> String {
        transformedCommits(commits, separator: " ") { $0.shortName() }
    }

    @objc(toSHAAndHeadingString:)
    class func toSHAAndHeadingString(_ commits: [PBGitCommit]) -> String {
        transformedCommits(commits, separator: "\n") {
            let sha = $0.sha as NSString
            return "\(sha.substring(to: 10)) (\($0.subject))"
        }
    }

    @objc(toPatch:)
    class func toPatch(_ commits: [PBGitCommit]) -> String {
        transformedCommits(commits, separator: "\n\n\n") { $0.patch }
    }

    @objc(putStringToPasteboard:)
    class func putStringToPasteboard(_ string: String?) {
        guard let string, !string.isEmpty else {
            return
        }

        let pasteboard = NSPasteboard.general
        pasteboard.declareTypes([.string], owner: self)
        pasteboard.setString(string, forType: .string)
    }

    private static func transformedCommits(
        _ commits: [PBGitCommit],
        separator: String,
        transform: (PBGitCommit) -> String?
    ) -> String {
        commits.reversed().compactMap(transform).joined(separator: separator)
    }
}
