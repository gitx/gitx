import Foundation

@_cdecl("PBSearchModeForInteger")
func pbSearchModeForInteger(_ mode: Int) -> Int {
    let basic = PBHistorySearchMode.basic.rawValue
    let max = PBHistorySearchMode.max.rawValue
    return mode >= basic && mode < max ? mode : basic
}
