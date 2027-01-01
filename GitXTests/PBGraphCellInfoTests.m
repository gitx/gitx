//
//  PBGraphCellInfoTests.m
//  GitXTests
//
//  Characterization tests for PBGraphCellInfo, written before its
//  Objective-C-to-Swift migration.  PBGraphCellInfo owns a calloc'd array
//  of PBGitGraphLine structs and frees it on reassignment and on dealloc,
//  so every test hands it heap memory (or NULL) — never a stack address.
//

#import <XCTest/XCTest.h>

#import "PBGraphCellInfo.h"

@interface PBGraphCellInfoTests : XCTestCase
@end

@implementation PBGraphCellInfoTests

- (PBGraphCellInfo *)cellInfoWithPosition:(long)position lineCount:(long)lineCount
{
	struct PBGitGraphLine *lines = NULL;
	if (lineCount > 0)
		lines = calloc((size_t)lineCount, sizeof(struct PBGitGraphLine));
	PBGraphCellInfo *info = [[PBGraphCellInfo alloc] initWithPosition:position andLines:lines];
	info.nLines = lineCount;
	info.numColumns = 2;
	info.sign = '<';
	return info;
}

- (void)testInitStoresPositionAndLinesAndZeroesTheRest
{
	struct PBGitGraphLine *lines = calloc(1, sizeof(struct PBGitGraphLine));
	PBGraphCellInfo *info = [[PBGraphCellInfo alloc] initWithPosition:7 andLines:lines];

	XCTAssertEqual(info.position, 7);
	XCTAssertEqual(info.lines, lines);
	// The Objective-C implementation leaves these zero-initialized.
	XCTAssertEqual(info.nLines, 0);
	XCTAssertEqual(info.numColumns, 0);
	XCTAssertEqual(info.sign, 0);
}

- (void)testInitAcceptsNilLines
{
	PBGraphCellInfo *info = [[PBGraphCellInfo alloc] initWithPosition:0 andLines:NULL];

	// XCTAssertNil needs an object type, so compare the pointer directly.
	XCTAssertTrue(info.lines == NULL, @"lines should be NULL");
	info.nLines = 0;
	// A zero line count must not touch the NULL array.
	XCTAssertNoThrow([info description]);
}

- (void)testDescriptionFormat
{
	struct PBGitGraphLine *lines = calloc(1, sizeof(struct PBGitGraphLine));
	// A signed 1-bit field: assigning 1 reads back as -1.  Assigned through
	// a variable so clang doesn't constant-fold the truncation warning.
	int upper = 1;
	lines->upper = upper;
	lines->from = 5;
	lines->to = 7;
	lines->colorIndex = 3;

	PBGraphCellInfo *info = [[PBGraphCellInfo alloc] initWithPosition:3 andLines:lines];
	info.nLines = 1;
	info.numColumns = 2;
	info.sign = '<';

	NSString *description = [info description];

	XCTAssertEqualObjects(description, info.debugDescription);

	NSString *classPrefix = [NSString stringWithFormat:@"<%@: ", NSStringFromClass([PBGraphCellInfo class])];
	XCTAssertTrue([description hasPrefix:classPrefix],
				  @"description should start with the class name and pointer: %@", description);
	XCTAssertTrue([description containsString:@"position: 3 numColumns: 2 nLines: 1 sign: '<'>"],
				  @"description should contain the scalar fields: %@", description);
	XCTAssertTrue([description containsString:@"\n\t<upper: -1 from: 5 to: 7 colorIndex: 3>"],
				  @"description should contain the signed bit-field values: %@", description);
}

- (void)testDescriptionOnlyDescribesNLinesLines
{
	PBGraphCellInfo *info = [self cellInfoWithPosition:1 lineCount:3];
	info.nLines = 1;

	NSString *description = [info description];
	XCTAssertEqual([description componentsSeparatedByString:@"\n\t<upper:"].count, 2,
				   @"only the first nLines entries should be described: %@", description);
}

- (void)testSettingLinesReplacesTheArray
{
	PBGraphCellInfo *info = [self cellInfoWithPosition:2 lineCount:2];
	struct PBGitGraphLine *first = info.lines;
	first->from = 42;

	struct PBGitGraphLine *replacement = calloc(2, sizeof(struct PBGitGraphLine));
	replacement->to = 99;
	info.lines = replacement;

	XCTAssertEqual(info.lines, replacement);
	XCTAssertNotEqual(first, replacement);
	// The previous array was freed by the setter; reading it would be a
	// use-after-free, so only the new array is inspected here.  XCTAssertEqual
	// cannot take the typeof of a bit-field, so copy it out first.
	int to = info.lines[0].to;
	XCTAssertEqual(to, 99);
}

- (void)testDeallocReleasesTheLinesArray
{
	@autoreleasepool {
		PBGraphCellInfo *info = [self cellInfoWithPosition:4 lineCount:4];
		info.nLines = 4;
		(void)[info description];
	}
	// A missing or double free would surface as a leak-check failure or a
	// crash here; surviving the release is the assertion.
}

@end