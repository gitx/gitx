import Foundation

extension PBGitRepository {
    @objc(taskWithArguments:)
    dynamic func task(withArguments arguments: NSArray?) -> PBTask {
        PBRepositoryCreateTask(self, arguments) as! PBTask
    }

    @objc(launchTaskWithArguments:input:error:)
    dynamic func launchTask(withArguments arguments: NSArray?, input: NSString?,
                            error: AutoreleasingUnsafeMutablePointer<NSError?>?) -> Bool {
        let task = PBRepositoryTaskForArguments(self, arguments)
        PBRepositorySetTaskInput(task, input, false)
        return PBRepositoryLaunchTask(task, error)
    }

    @objc(launchTaskWithArguments:error:)
    dynamic func launchTask(withArguments arguments: NSArray?,
                            error: AutoreleasingUnsafeMutablePointer<NSError?>?) -> Bool {
        launchTask(withArguments: arguments, input: nil, error: error)
    }

    @objc(outputOfTaskWithArguments:input:error:)
    dynamic func outputOfTask(withArguments arguments: NSArray?, input: NSString?,
                              error: AutoreleasingUnsafeMutablePointer<NSError?>?) -> NSString? {
        let task = PBRepositoryTaskForArguments(self, arguments)
        PBRepositorySetTaskInput(task, input, false)
        guard PBRepositoryLaunchTask(task, error) else { return nil }
        return PBRepositoryTaskOutput(task, true) as? NSString
    }

    @objc(outputOfTaskWithArguments:error:)
    dynamic func outputOfTask(withArguments arguments: NSArray?,
                              error: AutoreleasingUnsafeMutablePointer<NSError?>?) -> NSString? {
        outputOfTask(withArguments: arguments, input: nil, error: error)
    }

    func outputOfTask(withArguments arguments: [String]) throws -> String {
        var error: NSError?
        let output = outputOfTask(withArguments: arguments as NSArray, error: &error)
        guard let output else {
            throw error ?? NSError(domain: NSCocoaErrorDomain, code: NSFileReadUnknownError)
        }
        return output as String
    }

    @objc(outputForCommand:)
    dynamic func output(forCommand command: NSString?) -> NSString? {
        output(forArguments: PBRepositorySplitCommand(command) as? NSArray,
               inputString: nil, byExtendingEnvironment: nil, retValue: nil)
    }

    @objc(outputForCommand:retValue:)
    dynamic func output(forCommand command: NSString?, retValue: UnsafeMutablePointer<Int32>?) -> NSString? {
        output(forArguments: PBRepositorySplitCommand(command) as? NSArray,
               inputString: nil, byExtendingEnvironment: nil, retValue: retValue)
    }

    @objc(outputForArguments:)
    dynamic func output(forArguments arguments: NSArray?) -> NSString? {
        output(forArguments: arguments, inputString: nil, byExtendingEnvironment: nil, retValue: nil)
    }

    @objc(outputInWorkdirForArguments:)
    dynamic func outputInWorkdir(forArguments arguments: NSArray?) -> NSString? {
        output(forArguments: arguments, inputString: nil, byExtendingEnvironment: nil, retValue: nil)
    }

    @objc(outputInWorkdirForArguments:retValue:)
    dynamic func outputInWorkdir(forArguments arguments: NSArray?, retValue: UnsafeMutablePointer<Int32>?) -> NSString? {
        output(forArguments: arguments, inputString: nil, byExtendingEnvironment: nil, retValue: retValue)
    }

    @objc(outputForArguments:retValue:)
    dynamic func output(forArguments arguments: NSArray?, retValue: UnsafeMutablePointer<Int32>?) -> NSString? {
        output(forArguments: arguments, inputString: nil, byExtendingEnvironment: nil, retValue: retValue)
    }

    @objc(outputForArguments:inputString:retValue:)
    dynamic func output(forArguments arguments: NSArray?, inputString: NSString?,
                        retValue: UnsafeMutablePointer<Int32>?) -> NSString? {
        output(forArguments: arguments, inputString: inputString, byExtendingEnvironment: nil, retValue: retValue)
    }

    @objc(outputForArguments:inputString:byExtendingEnvironment:retValue:)
    dynamic func output(forArguments arguments: NSArray?, inputString: NSString?, byExtendingEnvironment environment: NSDictionary?,
                        retValue: UnsafeMutablePointer<Int32>?) -> NSString? {
        let task = PBRepositoryTaskForArguments(self, arguments)
        PBRepositorySetTaskInput(task, inputString, true)
        PBRepositorySetTaskEnvironment(task, environment)
        var error: NSError?
        guard PBRepositoryLaunchTask(task, &error) else {
            PBRepositoryLogTaskError(error)
            if let retValue { retValue.pointee = PBRepositoryTaskErrorStatus(error) }
            return nil
        }
        retValue?.pointee = 0
        return PBRepositoryTaskOutput(task, false) as? NSString
    }
}
