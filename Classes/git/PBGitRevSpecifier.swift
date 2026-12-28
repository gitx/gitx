//
//  PBGitRevSpecifier.swift
//  GitX
//
//  Converted from PBGitRevSpecifier.m
//

import Cocoa

// Mirrors the file-local helper from PBGitRevSpecifier.m. I believe this
// relates loosely to parts of git-check-ref-format.
// cf. https://www.kernel.org/pub/software/scm/git/docs/git-check-ref-format.html
private func containsComplexRefCharSequence(_ refString: String) -> Bool {
    return refString.hasPrefix("-")
        || refString.rangeOfCharacter(from: CharacterSet(charactersIn: " ~^:")) != nil
        || refString.range(of: "..") != nil
        || refString.range(of: "@{") != nil
}

@objc class PBGitRevSpecifier: NSObject, NSCopying {

    // MARK: - Storage

    // The original stored exactly what initWithParameters:description: was
    // handed. The assertion in the designated initializer guards against
    // programming errors, but the storage stays optional so an unarchived
    // spec without a "Parameters" entry mirrors the original's behavior with
    // nil parameters (empty description, no simple ref, zero hash).
    @objc private(set) var parameters: NSArray?

    // The header exposes `description` as a retain property shadowing
    // NSObject's. Swift cannot widen the inherited read-only override to
    // read-write, so the property's setter lives in setDescription(_:) below.
    private var storedDescription: String?

    @objc var workingDirectory: URL?

    @objc private(set) var isSimpleRef: Bool = false

    // MARK: - Initialization

    // internal designated init
    @objc init(parameters params: NSArray?, description descrip: String?) {
        // NSParameterAssert is a function-like macro and unavailable in Swift;
        // this reproduces its raise exactly (same exception name and reason).
        // The project never defines NS_BLOCK_ASSERTIONS, so the original's
        // assertion stayed live in every configuration and this one does too.
        if params == nil {
            NSException.raise(.internalInconsistencyException,
                              format: "Invalid parameter not satisfying: %@",
                              arguments: getVaList(["params != nil"]))
        }

        parameters = params
        storedDescription = descrip

        if let parameters = params, parameters.count == 1 {
            isSimpleRef = !containsComplexRefCharSequence(parameters[0] as! String)
        }

        super.init()
    }

    @objc convenience init(parameters params: NSArray?) {
        self.init(parameters: params, description: nil)
    }

    @objc convenience init(ref: PBGitRef) {
        self.init(parameters: [ref.ref], description: ref.shortName())
    }

    // The original header declared only <NSCopying>; the coding methods
    // existed without a formal NSCoding conformance, so expose the original
    // selectors explicitly instead of declaring the conformance, which would
    // change what conformsToProtocol: answers. The original also decoded
    // without class checks, so mirror decodeObjectForKey: here. The original
    // archived exactly these two keys; workingDirectory is deliberately not
    // part of the archive, matching the original.
    // The original implemented initWithCoder:/encodeWithCoder: without
    // declaring <NSCoding> in its header, so expose the original selectors
    // explicitly instead of adding the conformance, which would change what
    // conformsToProtocol: answers.
    @objc(initWithCoder:) required convenience init?(coder decoder: NSCoder) {
        let decodedParameters = decoder.decodeObject(forKey: "Parameters") as? NSArray
        let decodedDescription = decoder.decodeObject(forKey: "Description") as? String

        self.init(parameters: decodedParameters, description: decodedDescription)
    }

    // MARK: - Predefined branch specs

    @objc class func allBranchesRevSpec() -> PBGitRevSpecifier {
        // Using --all here would include refs like refs/notes/commits, which probably isn't what we want.
        return PBGitRevSpecifier(parameters: ["--branches", "--remotes", "--tags", "--glob=refs/stash*", "HEAD"],
                                 description: "All branches")
    }

    @objc class func localBranchesRevSpec() -> PBGitRevSpecifier {
        return PBGitRevSpecifier(parameters: ["--branches", "HEAD"], description: "Local branches")
    }

    // MARK: - Branch spec predicates

    @objc func isAllBranchesRev() -> Bool {
        return isEqual(PBGitRevSpecifier.allBranchesRevSpec())
    }

    @objc func isLocalBranchesRev() -> Bool {
        return isEqual(PBGitRevSpecifier.localBranchesRevSpec())
    }

    // MARK: - Refs

    @objc func simpleRef() -> String? {
        if !isSimpleRef {
            return nil
        }
        return parameters?.firstObject as? String
    }

    @objc func ref() -> PBGitRef? {
        guard let simpleRef = simpleRef() else {
            return nil
        }
        return PBGitRef(from: simpleRef)
    }

    // MARK: - Description

    // NSObject's description, kept for the header's `(retain) NSString
    // *description` property: falls back to the space-joined parameters when
    // no description was stored, exactly like the original getter. The
    // original could only return nil when parameters was nil, and the
    // initializer's assertion rules that state out, so the fallback below is
    // unreachable defense rather than reachable behavior.
    override var description: String {
        if let storedDescription = storedDescription {
            return storedDescription
        }
        return parameters?.componentsJoined(by: " ") ?? ""
    }

    // The header's readwrite `description` property; Swift cannot attach the
    // setter to the override above, so it lives here as its own @objc method.
    @objc func setDescription(_ description: String?) {
        storedDescription = description
    }

    // MARK: - Title

    @objc var title: String? {
        let description = self.description

        if description == "HEAD" {
            return "detached HEAD"
        }
        if isSimpleRef {
            return ref()?.shortName()
        }
        // The prefix strips mirror the original's substringFromIndex: calls,
        // which cut in UTF-16 units rather than grapheme clusters.
        if description.hasPrefix("-S") {
            return (description as NSString).substring(from: ("-S" as NSString).length)
        }
        if description.hasPrefix("HEAD -- ") {
            return (description as NSString).substring(from: ("HEAD -- " as NSString).length)
        }
        if description.hasPrefix("-- ") {
            return (description as NSString).substring(from: ("-- " as NSString).length)
        }
        return description
    }

    // MARK: - Path limiter

    @objc func hasPathLimiter() -> Bool {
        for case let param as String in parameters ?? [] {
            if param == "--" {
                return true
            }
        }
        return false
    }

    // MARK: - Equality and hashing

    // The original compared two specs without checking their class, so any
    // object that didn't answer isSimpleRef: would raise. Comparing only
    // PBGitRevSpecifier instances keeps that behavior for the reachable cases
    // and answers false instead of raising for everything else.
    override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? PBGitRevSpecifier else {
            return false
        }

        if isSimpleRef != other.isSimpleRef {
            return false
        }

        if isSimpleRef {
            let lhs = parameters?.firstObject as! String
            let rhs = other.parameters?.firstObject as! String
            return (lhs as NSString).isEqual(rhs)
        }

        // Both description getters are non-nil for any live spec: the
        // initializer's assertion rules the nil-parameters state out.
        return (description as NSString).isEqual(other.description)
    }

    override var hash: Int {
        if isSimpleRef {
            return (parameters?.firstObject as! String).hashValue
        }
        return description.hashValue
    }

    // MARK: - NSCopying

    func copy(with zone: NSZone?) -> Any {
        // The original copied through [self class], but the repo has no
        // subclasses, so the concrete class is equivalent here.
        let copy = PBGitRevSpecifier(parameters: parameters)
        // The original copied the description *getter*, so a spec without a
        // stored description gives its copy the joined fallback as its stored
        // description.
        copy.storedDescription = description
        copy.workingDirectory = workingDirectory
        return copy
    }

    // MARK: - NSCoding

    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        // The original encoded the stored description ivar, not the
        // description getter, so the joined fallback is never archived.
        coder.encode(storedDescription, forKey: "Description")
        coder.encode(parameters, forKey: "Parameters")
    }
}