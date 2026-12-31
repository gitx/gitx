//
//  PBGitBinaryVersionTests.m
//  GitXTests
//

#import <XCTest/XCTest.h>
#import "PBGitBinary.h"

@interface PBGitBinary (VersionTesting)
+ (NSString *)extractGitVersion:(NSString *)versionString;
+ (BOOL)acceptBinary:(NSString *)path;
@end

@interface PBGitBinaryVersionTests : XCTestCase
@end

@implementation PBGitBinaryVersionTests

- (void)testTheGitInUseReportsItsVersion
{
	NSString *path = [PBGitBinary path];
	XCTAssertNotNil(path, @"no git was found, so nothing below means anything");

	NSTask *task = [[NSTask alloc] init];
	task.executableURL = [NSURL fileURLWithPath:path];
	task.arguments = @[ @"--version" ];
	NSPipe *pipe = [NSPipe pipe];
	task.standardOutput = pipe;
	XCTAssertTrue([task launchAndReturnError:NULL]);
	NSData *output = [pipe.fileHandleForReading readDataToEndOfFile];
	[task waitUntilExit];

	NSString *expected = [PBGitBinary extractGitVersion:[[NSString alloc] initWithData:output encoding:NSUTF8StringEncoding]];

	XCTAssertNotNil([PBGitBinary version], @"every check against a minimum fails when the version is unknown");
	XCTAssertEqualObjects([PBGitBinary version], expected, @"the version has to be that of the git actually in use");
}

- (void)testAcceptingAGitAnnouncesItsVersion
{
	NSString *path = [PBGitBinary path];
	XCTAssertNotNil(path, @"no git was found, so nothing below means anything");

	XCTNSNotificationExpectation *announced = [[XCTNSNotificationExpectation alloc] initWithName:@"PBGitBinaryVersionDidChangeNotification"];

	XCTAssertTrue([PBGitBinary acceptBinary:path]);

	[self waitForExpectations:@[ announced ] timeout:5];
}

- (void)testAVersionMeetsTheMinimumItEquals
{
	XCTAssertTrue([PBGitBinary version:@"2.10" isAtLeast:@"2.10"]);
	XCTAssertTrue([PBGitBinary version:@"2.10.0" isAtLeast:@"2.10"]);
}

- (void)testEachPartIsComparedAsANumberNotAsText
{
	XCTAssertTrue([PBGitBinary version:@"2.10.0" isAtLeast:@"2.9"], @"10 is more than 9");
	XCTAssertFalse([PBGitBinary version:@"2.9.5" isAtLeast:@"2.10"], @"9 is less than 10");
}

- (void)testTheWorktreeBoundariesFallWhereGitDrewThem
{
	XCTAssertFalse([PBGitBinary version:@"2.4.6" isAtLeast:@PBGitWorktreePruneVersion]);
	XCTAssertTrue([PBGitBinary version:@"2.5.0" isAtLeast:@PBGitWorktreePruneVersion]);

	XCTAssertFalse([PBGitBinary version:@"2.9.5" isAtLeast:@PBGitWorktreeLockVersion]);
	XCTAssertTrue([PBGitBinary version:@"2.10.0" isAtLeast:@PBGitWorktreeLockVersion]);

	XCTAssertFalse([PBGitBinary version:@"2.4.6" isAtLeast:@PBGitWorktreeAddVersion]);
	XCTAssertTrue([PBGitBinary version:@"2.5.0" isAtLeast:@PBGitWorktreeAddVersion]);

	XCTAssertFalse([PBGitBinary version:@"2.16.6" isAtLeast:@PBGitWorktreeRemoveVersion]);
	XCTAssertTrue([PBGitBinary version:@"2.17.0" isAtLeast:@PBGitWorktreeRemoveVersion]);

	XCTAssertFalse([PBGitBinary version:@"2.28.1" isAtLeast:@PBGitWorktreeRepairVersion]);
	XCTAssertTrue([PBGitBinary version:@"2.29.0" isAtLeast:@PBGitWorktreeRepairVersion]);

	XCTAssertFalse([PBGitBinary version:@"2.30.9" isAtLeast:@PBGitWorktreeStateVersion]);
	XCTAssertTrue([PBGitBinary version:@"2.31.0" isAtLeast:@PBGitWorktreeStateVersion]);
}

- (void)testAppleGitIsReadByItsVersionNumber
{
	NSString *version = [PBGitBinary extractGitVersion:@"git version 2.50.1 (Apple Git-155)"];

	XCTAssertEqualObjects(version, @"2.50.1");
	XCTAssertTrue([PBGitBinary version:version isAtLeast:@PBGitWorktreeStateVersion]);
}

- (void)testVersionExtractionUsesTheFirstMatchingNumericPrefix
{
	XCTAssertEqualObjects([PBGitBinary extractGitVersion:@"prefix git version 2.45.0-rc1, git version 3.0"], @"2.45.0");
	XCTAssertEqualObjects([PBGitBinary extractGitVersion:@"git version 2.50.1.windows.1"], @"2.50.1.");
	XCTAssertEqualObjects([PBGitBinary extractGitVersion:@"\U0001F680 git version 2.40.0"], @"2.40.0");
}

- (void)testVersionExtractionRejectsMissingOrUnrecognizedOutput
{
	XCTAssertNil([PBGitBinary extractGitVersion:nil]);
	XCTAssertNil([PBGitBinary extractGitVersion:@"Git version 2.45.0"]);
	XCTAssertNil([PBGitBinary extractGitVersion:@"git version unknown"]);
}

- (void)testAnUnknownVersionMeetsNoMinimum
{
	XCTAssertFalse([PBGitBinary version:nil isAtLeast:@"1.0"], @"a git whose version could not be read cannot be trusted with anything newer");
}

- (void)testTheExplanationNamesTheVersionNeededAndTheOneFound
{
	NSString *explanation = [PBGitBinary explanationForVersion:@"2.9.5" belowRequired:@"2.10"];

	XCTAssertTrue([explanation containsString:@"2.10"], @"%@", explanation);
	XCTAssertTrue([explanation containsString:@"2.9.5"], @"%@", explanation);
}

- (void)testTheExplanationStillReadsWhenNoVersionWasFound
{
	NSString *explanation = [PBGitBinary explanationForVersion:nil belowRequired:@"2.10"];

	XCTAssertTrue([explanation containsString:@"2.10"], @"%@", explanation);
	XCTAssertFalse([explanation containsString:@"(null)"], @"%@", explanation);
}

@end
