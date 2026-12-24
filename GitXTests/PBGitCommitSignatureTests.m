//
//  PBGitCommitSignatureTests.m
//  GitX
//

#import <XCTest/XCTest.h>
#import "PBGitCommit.h"

@interface PBGitCommit (SignatureTesting)
+ (NSString *)signatureStatusForGitCode:(nullable NSString *)statusCode signaturePresence:(nullable NSNumber *)signaturePresence;
- (NSString *)loadSignatureStatus;
- (nullable NSString *)loadSignatureDetails;
- (void)invalidateSignature;
@end

@interface PBSignatureRefreshTestCommit : PBGitCommit
@property (nonatomic, strong) XCTestExpectation *started;
@property (nonatomic, strong) dispatch_semaphore_t proceed;
@property (atomic) NSUInteger statusLoads;
@property (atomic) NSUInteger detailLoads;
@end

@implementation PBSignatureRefreshTestCommit
- (NSString *)loadSignatureStatus
{
	NSUInteger load = ++self.statusLoads;
	if (load == 1) {
		[self.started fulfill];
		dispatch_semaphore_wait(self.proceed, dispatch_time(DISPATCH_TIME_NOW, 5 * NSEC_PER_SEC));
	}
	return load == 1 ? @"Unknown" : @"Verified";
}

- (NSString *)loadSignatureDetails
{
	NSUInteger load = ++self.detailLoads;
	if (load == 1) {
		[self.started fulfill];
		dispatch_semaphore_wait(self.proceed, dispatch_time(DISPATCH_TIME_NOW, 5 * NSEC_PER_SEC));
	}
	return load == 1 ? @"old details" : @"new details";
}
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

- (void)testRefreshDiscardsAnInFlightStatusAndLoadsAgain
{
	NSObject *repository = [[NSObject alloc] init];
	PBSignatureRefreshTestCommit *commit = [[PBSignatureRefreshTestCommit alloc] initWithRepository:(id)repository andCommit:(id)[[NSObject alloc] init]];
	commit.started = [self expectationWithDescription:@"old status started"];
	commit.proceed = dispatch_semaphore_create(0);
	XCTAssertEqualObjects(commit.signatureStatus, @"Loading…");
	[self waitForExpectations:@[ commit.started ] timeout:1];

	[[NSNotificationCenter defaultCenter] postNotificationName:PBGitCommitSignaturesInvalidatedNotification object:repository];
	XCTestExpectation *changed = [self expectationForNotification:PBGitCommitSignatureStatusDidChangeNotification
														   object:commit
														  handler:^BOOL(NSNotification *notification) {
															  XCTAssertEqualObjects(commit.signatureStatus, @"Verified");
															  return YES;
														  }];
	XCTAssertEqualObjects(commit.signatureStatus, @"Loading…");
	[self waitForExpectations:@[ changed ] timeout:2];
	XCTestExpectation *staleChange = [self expectationForNotification:PBGitCommitSignatureStatusDidChangeNotification object:commit handler:nil];
	staleChange.inverted = YES;
	dispatch_semaphore_signal(commit.proceed);
	[self waitForExpectations:@[ staleChange ] timeout:1];
	XCTAssertEqualObjects(commit.signatureStatus, @"Verified");
	[[NSNotificationCenter defaultCenter] postNotificationName:PBGitCommitSignaturesInvalidatedNotification object:[[NSObject alloc] init]];
	XCTAssertEqualObjects(commit.signatureStatus, @"Verified");
	[[NSNotificationCenter defaultCenter] postNotificationName:PBGitCommitSignaturesInvalidatedNotification object:repository];
	XCTestExpectation *reloaded = [self expectationForNotification:PBGitCommitSignatureStatusDidChangeNotification object:commit handler:nil];
	XCTAssertEqualObjects(commit.signatureStatus, @"Loading…");
	[self waitForExpectations:@[ reloaded ] timeout:2];
}

- (void)testRefreshDiscardsInFlightDetailsAndClearsCachedDetails
{
	PBSignatureRefreshTestCommit *commit = [[PBSignatureRefreshTestCommit alloc] init];
	commit.started = [self expectationWithDescription:@"old details started"];
	commit.proceed = dispatch_semaphore_create(0);
	XCTestExpectation *finished = [self expectationWithDescription:@"old details discarded"];
	dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
		XCTAssertNil(commit.signatureDetails);
		[finished fulfill];
	});
	[self waitForExpectations:@[ commit.started ] timeout:1];
	[commit invalidateSignature];
	XCTAssertEqualObjects(commit.signatureDetails, @"new details");
	dispatch_semaphore_signal(commit.proceed);
	[self waitForExpectations:@[ finished ] timeout:2];
	XCTAssertEqualObjects(commit.signatureDetails, @"new details");
	[commit invalidateSignature];
	XCTAssertEqualObjects(commit.signatureDetails, @"new details");
	XCTAssertEqual(commit.detailLoads, 3u);
}

@end
