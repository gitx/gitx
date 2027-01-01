#import <XCTest/XCTest.h>

#import "PBGitTree.h"

@interface PBGitTree (BinaryHeaderTests)
- (BOOL)hasBinaryHeader:(NSString *)contents;
@end

@interface PBGitTreeBinaryHeaderTests : XCTestCase
@end

@implementation PBGitTreeBinaryHeaderTests

- (NSString *)stringOfLength:(NSUInteger)length nullAt:(NSUInteger)index
{
	NSMutableData *data = [NSMutableData dataWithLength:length * sizeof(unichar)];
	unichar *characters = data.mutableBytes;
	for (NSUInteger position = 0; position < length; position++)
		characters[position] = position == index ? 0 : 'a';
	return [[NSString alloc] initWithCharacters:characters length:length];
}

- (void)testEmptyNilAndTextHeadersAreNotBinary
{
	PBGitTree *tree = [PBGitTree new];
	XCTAssertFalse([tree hasBinaryHeader:nil]);
	XCTAssertFalse([tree hasBinaryHeader:@""]);
	XCTAssertFalse([tree hasBinaryHeader:@"plain text"]);
}

- (void)testNullBytesAreDetectedWithinTheInspectedPrefix
{
	PBGitTree *tree = [PBGitTree new];
	XCTAssertTrue([tree hasBinaryHeader:[self stringOfLength:3 nullAt:0]]);
	XCTAssertTrue([tree hasBinaryHeader:[self stringOfLength:7999 nullAt:7998]]);
	XCTAssertTrue([tree hasBinaryHeader:[self stringOfLength:8000 nullAt:7998]]);
}

- (void)testNullBytesBeyondTheInspectedPrefixAreIgnored
{
	PBGitTree *tree = [PBGitTree new];
	XCTAssertFalse([tree hasBinaryHeader:[self stringOfLength:8000 nullAt:7999]]);
	XCTAssertFalse([tree hasBinaryHeader:[self stringOfLength:8100 nullAt:8099]]);
}

@end
