import Foundation

@objc(PBWebChangesCopyText)
final class PBWebChangesCopyText: NSObject {
    @objc(appendLines:toArray:)
    static func appendLines(_ lines: [NSString], to array: NSMutableArray) {
        for line in lines {
            guard line.length > 0 else {
                array.add(line)
                continue
            }

            var characters = [unichar](repeating: 0, count: line.length - 1)
            if !characters.isEmpty {
                line.getCharacters(&characters, range: NSRange(location: 1, length: characters.count))
            }
            array.add(NSString(characters: characters, length: characters.count))
        }
    }
}
