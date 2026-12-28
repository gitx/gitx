import AppKit
import ObjectiveC

private var appearanceObservationKey: UInt8 = 0

private final class AppearanceObserver {
    weak var observer: AnyObject?
    var observation: NSKeyValueObservation?
}

extension NSAppearance {
    @objc func isDarkMode() -> Bool {
        bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
    }
}

extension NSApplication {
    @objc func isDarkMode() -> Bool {
        effectiveAppearance.isDarkMode()
    }

    @objc func registerObserverForAppearanceChanges(_ observer: AnyObject?) {
        let previous = objc_getAssociatedObject(self, &appearanceObservationKey) as? AppearanceObserver
        previous?.observation?.invalidate()

        let token = AppearanceObserver()
        token.observer = observer
        token.observation = observe(\.effectiveAppearance, options: []) { [weak token] _, _ in
            guard let observer = token?.observer else { return }
            NotificationCenter.default.post(name: Notification.Name("PBEffectiveAppearanceChanged"), object: observer)
        }
        objc_setAssociatedObject(self, &appearanceObservationKey, token, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }
}
