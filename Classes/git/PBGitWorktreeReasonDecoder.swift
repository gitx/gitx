import Foundation

@objc(PBGitWorktreeReasonDecoder)
final class PBGitWorktreeReasonDecoder: NSObject {
    @objc(decode:)
    static func decode(_ value: NSString) -> NSString {
        guard value.length >= 2, value.hasPrefix("\""), value.hasSuffix("\"") else {
            return value
        }

        let body = value.substring(with: NSRange(location: 1, length: value.length - 2)) as NSString
        let encoded = body.utf8String!
        let length = strlen(encoded)
        var bytes = [UInt8]()
        bytes.reserveCapacity(length)
        var index = 0

        // Octal escapes encode UTF-8 bytes, not individual characters.
        while index < length {
            let character = UInt8(bitPattern: encoded[index])
            index += 1
            guard character == UInt8(ascii: "\\"), index < length else {
                bytes.append(character)
                continue
            }

            var escaped = UInt8(bitPattern: encoded[index])
            index += 1
            if escaped >= UInt8(ascii: "0") && escaped <= UInt8(ascii: "7") {
                var octal = Int(escaped - UInt8(ascii: "0"))
                var digits = 0
                while digits < 2 && index < length {
                    let next = UInt8(bitPattern: encoded[index])
                    guard next >= UInt8(ascii: "0") && next <= UInt8(ascii: "7") else { break }
                    octal = octal * 8 + Int(next - UInt8(ascii: "0"))
                    index += 1
                    digits += 1
                }
                bytes.append(UInt8(truncatingIfNeeded: octal))
                continue
            }

            switch escaped {
            case UInt8(ascii: "n"): escaped = 10
            case UInt8(ascii: "t"): escaped = 9
            case UInt8(ascii: "r"): escaped = 13
            case UInt8(ascii: "f"): escaped = 12
            case UInt8(ascii: "v"): escaped = 11
            case UInt8(ascii: "b"): escaped = 8
            case UInt8(ascii: "a"): escaped = 7
            default: break
            }
            bytes.append(escaped)
        }

        guard let decoded = String(bytes: bytes, encoding: .utf8) else { return value }
        return decoded as NSString
    }
}
