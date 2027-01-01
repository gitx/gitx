import Foundation

@objc(PBTerminalUtil)
class PBTerminalUtilSwift: PBTerminalUtilCompatibility {
    @objc(nameForHandler:)
    dynamic class func name(forHandler handler: NSString?) -> NSString? {
        if handler?.isEqual(to: PBTerminalHandlerTerminal) == true { return "Terminal" }
        if handler?.isEqual(to: PBTerminalHandleriTerm2) == true { return "iTerm2" }
        if handler?.isEqual(to: PBTerminalHandlerGhostty) == true { return "Ghostty" }
        return nil
    }

    @objc(minimumVersionForHandler:)
    dynamic class func minimumVersion(forHandler handler: NSString?) -> NSString? {
        handler?.isEqual(to: PBTerminalHandlerGhostty) == true ? "1.3.0" : nil
    }

    @objc(handlerSupportsTabs:)
    dynamic class func handlerSupportsTabs(_ handler: NSString?) -> Bool {
        handler?.isEqual(to: PBTerminalHandleriTerm2) == true ||
            handler?.isEqual(to: PBTerminalHandlerGhostty) == true
    }

    @objc(sessionPlanWhenRunning:hasOpenWindow:openAsTab:)
    dynamic class func sessionPlan(whenRunning running: Bool, hasOpenWindow: Bool, openAsTab: Bool) -> PBTerminalSessionPlan {
        if !running { return .launchedWindow }
        if openAsTab && hasOpenWindow { return .newTab }
        return .newWindow
    }

    @objc(runCommand:inDirectory:)
    dynamic func runCommand(_ command: NSString?, inDirectory directory: NSURL?) {
        let ran: Bool
        switch PBTerminalSelectedHandler() {
        case .iTerm2:
            ran = PBTerminalRunITerm2(self, command, directory)
        case .ghostty:
            ran = PBTerminalRunGhostty(self, command, directory)
        default:
            ran = false
        }
        if !ran && !PBTerminalRunTerminal(self, command, directory) {
            NSLog("No usable terminal handler found")
        }
    }
}
