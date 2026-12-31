import Foundation

@objc(PBGitXProtocol)
class PBGitXProtocol: URLProtocol {
    private var gitTask: PBTask?

    override class func canInit(with request: URLRequest) -> Bool {
        request.url?.scheme?.lowercased() == "gitx"
    }

    override func startLoading() {
        guard let repository = URLProtocol.property(forKey: PBGitXProtocolRepositoryKey, in: request) as? PBGitRepository else {
            client?.urlProtocol(self, didFailWithError: NSError(domain: NSURLErrorDomain, code: 0))
            return
        }

        // Preserve NSString's path bounds checks and Objective-C's nil formatting.
        let url = request.url as NSURL?
        let host = url?.host ?? "(null)"
        let path = (url?.path as NSString?)?.substring(from: 1) ?? "(null)"
        let task = repository.task(withArguments: ["cat-file", "blob", "\(host):\(path)"])
        gitTask = task
        task.perform { data, error in
            if let error {
                self.client?.urlProtocol(self, didFailWithError: error)
                return
            }
            PBGitXProtocolDeliverData(self, data)
            self.client?.urlProtocolDidFinishLoading(self)
        }

        PBGitXProtocolDeliverResponse(self)
    }

    override func stopLoading() {
        gitTask?.terminate()
    }
}
