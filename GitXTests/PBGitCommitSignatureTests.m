//
//  PBGitCommitSignatureTests.m
//  GitX
//

#import <XCTest/XCTest.h>
#import "PBGitCommit.h"

@interface PBGitCommit (SignatureTesting)
+ (NSString *)signatureStatusForGitCode:(nullable NSString *)statusCode signaturePresence:(nullable NSNumber *)signaturePresence;
- (NSString *)loadSignatureStatus;
@end

@interface PBStatusTestCommit : PBGitCommit
@property (nonatomic, strong) XCTestExpectation *started;
@property (nonatomic, strong) dispatch_semaphore_t proceed;
@property (nonatomic) NSUInteger loadCount;
@end

@implementation PBStatusTestCommit
- (NSString *)loadSignatureStatus
{
	XCTAssertFalse([NSThread isMainThread]);
	self.loadCount++;
	[self.started fulfill];
	dispatch_semaphore_wait(self.proceed, dispatch_time(DISPATCH_TIME_NOW, 5 * NSEC_PER_SEC));
	return @"Verified";
}
@end

@interface PBGitCommitSignatureTests : XCTestCase
@end

@implementation PBGitCommitSignatureTests

- (void)testACommitWithSignatureDataIsNotReportedAsUnsignedWhenGitReturnsNoSignature
{
	XCTAssertEqualObjects([PBGitCommit signatureStatusForGitCode:@"N" signaturePresence:@YES], @"Signed");
}

- (void)testAnUnsignedCommitRemainsUnsigned
{
	XCTAssertEqualObjects([PBGitCommit signatureStatusForGitCode:@"N" signaturePresence:@NO], @"Unsigned");
}

- (void)testMissingGitStatusDoesNotLookLikeAnUnsignedCommit
{
	XCTAssertEqualObjects([PBGitCommit signatureStatusForGitCode:nil signaturePresence:nil], @"Cannot verify");
	XCTAssertEqualObjects([PBGitCommit signatureStatusForGitCode:nil signaturePresence:@YES], @"Signed");
}

- (void)testKnownGitVerificationResultsArePreserved
{
	XCTAssertEqualObjects([PBGitCommit signatureStatusForGitCode:@"G" signaturePresence:nil], @"Verified");
	XCTAssertEqualObjects([PBGitCommit signatureStatusForGitCode:@"B" signaturePresence:nil], @"Invalid");
	XCTAssertEqualObjects([PBGitCommit signatureStatusForGitCode:@"E" signaturePresence:@YES], @"Signed");
}

- (void)testStatusLoadsOnceInBackgroundAndPublishesOnMainThread
{
	PBStatusTestCommit *commit = [[PBStatusTestCommit alloc] init];
	commit.started = [self expectationWithDescription:@"verification started"];
	commit.proceed = dispatch_semaphore_create(0);
	XCTestExpectation *changed = [self expectationForNotification:PBGitCommitSignatureStatusDidChangeNotification
														   object:commit
														  handler:^BOOL(NSNotification *notification) {
															  XCTAssertTrue([NSThread isMainThread]);
															  XCTAssertEqualObjects(commit.signatureStatus, @"Verified");
															  return YES;
														  }];
	XCTestExpectation *observed = [self keyValueObservingExpectationForObject:commit keyPath:@"signatureStatus" expectedValue:@"Verified"];

	XCTAssertEqualObjects(commit.signatureStatus, @"Loading…");
	[self waitForExpectations:@[ commit.started ] timeout:1];
	for (NSUInteger index = 0; index < 10; index++)
		XCTAssertEqualObjects(commit.signatureStatus, @"Loading…");
	dispatch_semaphore_signal(commit.proceed);
	[self waitForExpectations:@[ changed, observed ] timeout:2];
	XCTAssertEqualObjects(commit.signatureStatus, @"Verified");
	XCTAssertEqual(commit.loadCount, 1u);
}

@end
