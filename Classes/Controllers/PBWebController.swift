import AppKit

@objc(PBWebController)
@MainActor
class PBWebControllerSwift: PBWebControllerCompatibility {
    @objc(didLoad)
    dynamic func didLoad() {}

    @objc(webView:didClearWindowObject:forFrame:)
    dynamic func webView(_ view: Any?, didClearWindowObject object: Any?, forFrame frame: Any?) {
        PBWebControllerExposeToScript(self)
    }

    @objc(webView:didFinishLoadForFrame:)
    dynamic func webView(_ view: Any?, didFinishLoadForFrame frame: Any?) {
        pb_markFinishedLoading()
        if responds(to: #selector(didLoad)) {
            didLoad()
        }
        effectiveAppearanceDidChange(nil)
    }

    @objc(webView:decidePolicyForNavigationAction:request:frame:decisionListener:)
    dynamic func webView(_ view: Any?, decidePolicyForNavigationAction action: Any?, request: AnyObject?,
                         frame: Any?, decisionListener listener: AnyObject?) {
        if PBWebControllerIsExternalRequest(request) {
            PBWebControllerOpenExternalRequest(listener, request)
        } else {
            PBWebControllerUseNavigation(listener)
        }
    }

    @objc(webView:dragDestinationActionMaskForDraggingInfo:)
    dynamic func webView(_ view: Any?, dragDestinationActionMaskForDraggingInfo info: Any?) -> UInt {
        0
    }

    @objc(isFeatureEnabled:)
    dynamic func isFeatureEnabled(_ feature: NSString?) -> Bool {
        if feature?.isEqual(to: "gravatar") == true { return PBGitDefaults.isGravatarEnabled() }
        if feature?.isEqual(to: "gist") == true { return PBGitDefaults.isGistEnabled() }
        if feature?.isEqual(to: "confirmGist") == true { return PBGitDefaults.confirmPublicGists() }
        if feature?.isEqual(to: "publicGist") == true { return PBGitDefaults.isGistPublic() }
        return true
    }

    @objc(preferencesChangedWithNotification:)
    dynamic func preferencesChanged(with notification: Notification?) {
        preferencesChanged()
    }

    @objc(windowWillStartLiveResizeWithNotification:)
    dynamic func windowWillStartLiveResize(with notification: Notification?) {
        view?.autoresizingMask = [.maxXMargin, .minYMargin, .maxYMargin, .height]
    }

    @objc(windowDidEndLiveResizeWithNotification:)
    dynamic func windowDidEndLiveResize(with notification: Notification?) {
        view?.autoresizingMask = [.minXMargin, .maxXMargin, .minYMargin, .maxYMargin, .width, .height]
        let resizedView = view
        let frame = frameForWebView()
        resizedView?.frame = frame
    }
}
