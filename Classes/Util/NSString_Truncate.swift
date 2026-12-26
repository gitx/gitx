//
//  NSString_Truncate.swift
//  GitX
//
//  Converted from NSString_Truncate.m
//

import Cocoa

// Mirrors the PBNSStringTruncateMode cases from NSString_Truncate.h, which is
// deliberately not part of the Swift bridging header. The mode parameter is a
// raw NSUInteger so that Objective-C callers casting an invalid integer into it
// still reach the raise below, exactly as in the Objective-C original.
private let pbTruncateModeCenter: UInt = 0
private let pbTruncateModeStart: UInt = 1
private let pbTruncateModeEnd: UInt = 2

extension NSString {

    // Both cutting helpers below take an index into `self` that a naive fixed-width
    // truncation would cut at, and nudge it to the nearest composed-character-sequence
    // boundary so the cut can't split a surrogate pair (or other multi-UTF-16-unit
    // grapheme) in two. Splitting one produces a UTF-16 string half of a surrogate
    // pair, which can't be encoded as valid UTF-8 and shows up as a broken glyph
    // wherever the truncated string is displayed.

    // For a retained prefix that ends just before cutIndex: if the character at
    // cutIndex belongs to a sequence that started earlier, back cutIndex off to the
    // start of that sequence, so the whole sequence is dropped rather than half-kept.
    private func pb_indexAtOrBeforeComposedCharacterBoundary(_ cutIndex: UInt) -> UInt {
        if cutIndex == 0 || cutIndex >= UInt(length) {
            return cutIndex
        }
        let index = Int(cutIndex)
        let sequence = rangeOfComposedCharacterSequence(at: index)
        if sequence.location < index {
            return UInt(sequence.location)
        }
        return cutIndex
    }

    // For a retained suffix that starts at cutIndex: if the character at cutIndex
    // belongs to a sequence that started earlier, push cutIndex forward past the end
    // of that sequence, so the whole sequence is dropped rather than half-kept.
    private func pb_indexAtOrAfterComposedCharacterBoundary(_ cutIndex: UInt) -> UInt {
        if cutIndex == 0 || cutIndex >= UInt(length) {
            return cutIndex
        }
        let index = Int(cutIndex)
        let sequence = rangeOfComposedCharacterSequence(at: index)
        if sequence.location < index {
            return UInt(sequence.location + sequence.length)
        }
        return cutIndex
    }

    @objc(truncateToLength:mode:indicator:)
    func truncate(toLength targetLength: UInt, mode: UInt, indicator indicatorString: String?) -> String {
        let indicator = indicatorString ?? "..."

        let stringLength = UInt(length)
        let indicatorLength = UInt((indicator as NSString).length)

        // The Objective-C original returned nil for an empty receiver here, but
        // that branch was unreachable: an empty string always fits targetLength.
        if stringLength <= targetLength {
            return self as String
        }

        // A targetLength shorter than the indicator itself leaves no room for any
        // of the string: without this the subtraction in End mode (targetLength -
        // indicatorLength) underflows into a huge index, and substring(to:) raises
        // an NSRangeException.
        var targetLength = targetLength
        if targetLength < indicatorLength {
            targetLength = indicatorLength
        }

        switch mode {
        case pbTruncateModeCenter:
            // Center spends half the budget on each end, so the tail it keeps is
            // (targetLength / 2) - indicatorLength characters long: once the
            // indicator alone fills that half, the tail goes negative and pushes
            // lastCut past the end of the string. Keep no tail at all in that case.
            let headLength = min(targetLength / 2, stringLength)
            let tailLength = (targetLength / 2) > indicatorLength ? (targetLength / 2) - indicatorLength : 0
            let firstCut = pb_indexAtOrBeforeComposedCharacterBoundary(headLength)
            let lastCut = pb_indexAtOrAfterComposedCharacterBoundary(stringLength - tailLength)
            let firstPart = substring(to: Int(firstCut))
            let lastPart = substring(from: Int(lastCut))
            return "\(firstPart)\(indicator)\(lastPart)"
        case pbTruncateModeStart:
            // The Objective-C original computed (stringLength - targetLength) +
            // indicatorLength in NSUInteger arithmetic. Once the indicator clamp
            // above pushed targetLength past stringLength, that subtraction wrapped
            // around to exactly stringLength; Swift traps on the underflow instead,
            // so reproduce the wrapped result with an explicit guard.
            let rawCut: UInt
            if targetLength > stringLength {
                rawCut = stringLength
            } else {
                rawCut = (stringLength - targetLength) + indicatorLength
            }
            let cut = pb_indexAtOrAfterComposedCharacterBoundary(rawCut)
            return "\(indicator)\(substring(from: Int(cut)))"
        case pbTruncateModeEnd:
            let cut = pb_indexAtOrBeforeComposedCharacterBoundary(targetLength - indicatorLength)
            return "\(substring(to: Int(cut)))\(indicator)"
        default:
            let exception = NSException(
                name: .invalidArgumentException,
                reason: "[\(type(of: self))] \(NSStringFromSelector(#selector(NSString.truncate(toLength:mode:indicator:)))) called with nonsensical value for 'mode' (mode = \(Int32(truncatingIfNeeded: mode))) ***",
                userInfo: nil)
            exception.raise()
            fatalError("NSException.raise() always throws; this line is unreachable")
        }
    }
}