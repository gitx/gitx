//
//  GitXCommitCopierTests.m
//  GitXTests
//

#import <XCTest/XCTest.h>
#import "GitXCommitCopier.h"
#import "PBGitCommit.h"

// A commit that cannot produce a patch, which is what the copier is handed
// whenever the format-patch task fails for the selected commit.
@interface PBPatchlessCommit : PBGitCommit
@end

@implementation PBPatchlessCommit

- (NSString *)patch
{
	return nil;
}

@end

@interface PBTestGitCommit : PBGitCommit
@property (nonatomic, copy) NSString *testSHA;
@property (nonatomic, copy) NSString *testShortName;
@property (nonatomic, copy) NSString *testSubject;
@property (nonatomic, copy, nullable) NSString *testPatch;
@end

@implementation PBTestGitCommit

- (NSString *)SHA
{
	return self.testSHA;
}

- (NSString *)shortName
{
	return self.testShortName;
}

- (NSString *)subject
{
	return self.testSubject;
}

- (NSString *)patch
{
	return self.testPatch;
}

@end

static PBTestGitCommit *PBTestCommit(NSString *sha, NSString *shortName, NSString *subject, NSString *_Nullable patch)
{
	PBTestGitCommit *commit = [[PBTestGitCommit alloc] init];
	commit.testSHA = sha;
	commit.testShortName = shortName;
	commit.testSubject = subject;
	commit.testPatch = patch;
	return commit;
}

@interface GitXCommitCopierTests : XCTestCase
@end

@implementation GitXCommitCopierTests

- (void)testCopiesTheCommitsWhosePatchIsMissingWithoutRaising
{
	PBPatchlessCommit *commit = [[PBPatchlessCommit alloc] init];

	XCTAssertNoThrow([GitXCommitCopier toPatch:@[ commit ]]);
	XCTAssertEqualObjects([GitXCommitCopier toPatch:@[ commit ]], @"");
}

- (void)testFormatsCommitsInReverseOrderAndSkipsMissingPatches
{
	PBGitCommit *first = PBTestCommit(@"0123456789aaaaaaaa", @"first", @"first heading", @"first patch");
	PBGitCommit *missingPatch = PBTestCommit(@"1111111111bbbbbbbb", @"middle", @"middle heading", nil);
	PBGitCommit *last = PBTestCommit(@"fedcba9876cccccccc", @"last", @"last heading", @"last patch");
	NSArray<PBGitCommit *> *commits = @[ first, missingPatch, last ];

	XCTAssertEqualObjects([GitXCommitCopier toFullSHA:commits], @"fedcba9876cccccccc\n1111111111bbbbbbbb\n0123456789aaaaaaaa");
	XCTAssertEqualObjects([GitXCommitCopier toShortName:commits], @"last middle first");
	XCTAssertEqualObjects([GitXCommitCopier toSHAAndHeadingString:commits],
						  @"fedcba9876 (last heading)\n1111111111 (middle heading)\n0123456789 (first heading)");
	XCTAssertEqualObjects([GitXCommitCopier toPatch:commits], @"last patch\n\n\nfirst patch");
}

- (void)testEmptyCommitListProducesEmptyStrings
{
	NSArray<PBGitCommit *> *commits = @[];

	XCTAssertEqualObjects([GitXCommitCopier toFullSHA:commits], @"");
	XCTAssertEqualObjects([GitXCommitCopier toShortName:commits], @"");
	XCTAssertEqualObjects([GitXCommitCopier toSHAAndHeadingString:commits], @"");
	XCTAssertEqualObjects([GitXCommitCopier toPatch:commits], @"");
}

- (void)testHeadingRaisesWhenSHAIsShorterThanTenCharacters
{
	PBGitCommit *commit = PBTestCommit(@"123456789", @"short", @"short SHA", nil);

	XCTAssertThrowsSpecificNamed([GitXCommitCopier toSHAAndHeadingString:@[ commit ]], NSException, NSRangeException);
}

@end
