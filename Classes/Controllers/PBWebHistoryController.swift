import AppKit

@objc(PBWebHistoryController)
@MainActor
class PBWebHistoryControllerSwift: PBWebHistoryControllerCompatibility {
    private static let signatureQueue: OperationQueue = {
        let queue = OperationQueue()
        queue.maxConcurrentOperationCount = 4
        return queue
    }()

    @objc(changeContentTo:)
    dynamic func changeContent(to commits: AnyObject?) {
        guard let commits, PBWebHistoryCommitCount(commits) != 0, pb_finishedLoading() else { return }
        if PBWebHistoryCommitCount(commits) == 1 {
            pb_showFirstCommit(commits)
        } else {
            pb_showMultipleSelection()
        }
    }

    @objc(loadSignatureDetailsForCommit:)
    dynamic func loadSignatureDetails(forCommit commit: AnyObject?) {
        let oid = PBWebHistoryCommitOID(commit)
        let generation = signatureDetailsGeneration &+ 1
        signatureDetailsGeneration = generation
        Self.signatureQueue.addOperation { [self] in
            let stillSelected = DispatchQueue.main.sync {
                generation == signatureDetailsGeneration && pb_matchesOID(oid)
            }
            guard stillSelected else { return }
            let details = PBWebHistorySignatureDetails(commit)
            DispatchQueue.main.async { [self] in
                if let details, generation == signatureDetailsGeneration {
                    signatureDetailsLoaded(details, forOID: oid)
                }
            }
        }
    }

    @objc(signatureDetailsLoaded:forOID:)
    dynamic func signatureDetailsLoaded(_ details: AnyObject?, forOID oid: AnyObject?) {
        if pb_matchesOID(oid) {
            PBWebHistoryShowSignatureDetails(self, details)
        }
    }

    @objc(commitSummaryLoaded:forOID:)
    dynamic func commitSummaryLoaded(_ summary: AnyObject?, forOID oid: AnyObject?) {
        guard pb_matchesOID(oid) else { return }
        PBWebHistoryShowSummary(self, summary)
    }

    @objc(preferencesChanged)
    override dynamic func preferencesChanged() {
        DispatchQueue.main.async { [self] in
            PBWebHistoryEnableFeatures(self)
        }
    }
}
