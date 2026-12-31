import Cocoa
import ObjectiveGit

@objc(PBGitHistoryGrapher)
class PBGitHistoryGrapher: NSObject {
    private weak var delegate: PBGitHistoryGrapherDelegate?
    private let currentQueue: OperationQueue
    private var searchOIDs: Set<GTOID>
    @objc private dynamic var grapher = PBGitGrapher()
    private let viewAllBranches: Bool

    @objc(initWithBaseCommits:viewAllBranches:queue:delegate:)
    init(baseCommits: Set<GTOID>, viewAllBranches: Bool, queue: OperationQueue,
         delegate: PBGitHistoryGrapherDelegate?) {
        self.delegate = delegate
        self.currentQueue = queue
        self.searchOIDs = baseCommits
        self.viewAllBranches = viewAllBranches
        super.init()
    }

    @objc(sendCommits:)
    dynamic func sendCommits(_ commits: [PBGitCommit]) {
        DispatchQueue.main.async {
            self.delegate?.updateCommits(fromGrapher: [
                kCurrentQueueKey: self.currentQueue,
                kNewCommitsKey: commits
            ])
        }
    }

    @objc(graphCommits:)
    dynamic func graphCommits(_ revList: [PBGitCommit]?) {
        guard let revList, !revList.isEmpty else { return }

        let currentThread = Thread.current
        var lastUpdate = Date()
        var commits: [PBGitCommit] = []
        var counter = 0

        for commit in revList {
            if currentThread.isCancelled { return }
            let oid = commit.oid
            if viewAllBranches || searchOIDs.contains(oid) {
                grapher.decorate(commit)
                commits.append(commit)
                if !viewAllBranches {
                    searchOIDs.remove(oid)
                    searchOIDs.formUnion(commit.parents)
                }
            }
            counter += 1
            if counter % 100 == 0, Date().timeIntervalSince(lastUpdate) > 0.5 {
                sendCommits(commits)
                commits = []
                lastUpdate = Date()
            }
        }

        sendCommits(commits)
        DispatchQueue.main.async {
            self.delegate?.finishedGraphing()
        }
    }
}
