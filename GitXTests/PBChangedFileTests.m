//
//  PBChangedFileTests.m
//  GitXTests
//

#import <XCTest/XCTest.h>

#import "PBChangedFile.h"

@interface PBChangedFile (WebScriptCompatibility)
+ (BOOL)isSelectorExcludedFromWebScript:(SEL)selector;
+ (BOOL)isKeyExcludedFromWebScript:(const char *)name;
@end

@interface PBChangedFileTests : XCTestCase
@end

@implementation PBChangedFileTests

- (void)testNewFileIndexInfoContainsTheNullTerminator
{
	PBChangedFile *file = [[PBChangedFile alloc] initWithPath:@"new.txt"];
	file.status = NEW;
	NSString *expected = [NSString stringWithFormat:@"0 0000000000000000000000000000000000000000\tnew.txt%C", (unichar)0];

	XCTAssertEqualObjects(file.indexInfo, expected);
}

- (void)testTrackedFileIndexInfoUsesItsBlobModeAndSHA
{
	PBChangedFile *file = [[PBChangedFile alloc] initWithPath:@"tracked.txt"];
	file.status = MODIFIED;
	file.commitBlobMode = @"100644";
	file.commitBlobSHA = @"0123456789012345678901234567890123456789";
	NSString *expected = [NSString stringWithFormat:@"%@ %@\ttracked.txt%C",
												 file.commitBlobMode,
												 file.commitBlobSHA,
												 (unichar)0];

	XCTAssertEqualObjects(file.indexInfo, expected);
}

- (void)testMissingBlobModeUsesTheObjectiveCNullFormatting
{
	PBChangedFile *file = [[PBChangedFile alloc] initWithPath:@"tracked.txt"];
	file.status = MODIFIED;
	file.commitBlobSHA = @"0123456789012345678901234567890123456789";

	XCTAssertEqualObjects(file.indexInfo,
						  @"(null) 0123456789012345678901234567890123456789\ttracked.txt\0");
}

- (void)testTrackedFileWithoutABlobSHAThrowsAnAssertionException
{
	PBChangedFile *file = [[PBChangedFile alloc] initWithPath:@"tracked.txt"];
	file.status = MODIFIED;

	XCTAssertThrowsSpecificNamed((void)file.indexInfo, NSException, NSInternalInconsistencyException);
}

- (void)testWebScriptCanAccessEverySelectorAndKey
{
	XCTAssertFalse([PBChangedFile isSelectorExcludedFromWebScript:@selector(indexInfo)]);
	XCTAssertFalse([PBChangedFile isKeyExcludedFromWebScript:"path"]);
}

@end
