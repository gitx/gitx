//
//  PBWebHistoryControllerCurrentRefTests.m
//  GitXTests
//

#import <XCTest/XCTest.h>
#import "PBWebHistoryController.h"
#import "PBGitRepository.h"

// The details pane asks the repository which branch is current every time it
// shows a commit it has not shown before, so the answer is named here the same
// way the other suites name the seams they drive.
@interface PBWebHistoryController (PBCurrentRefTests)
+ (NSString *)nameOfCurrentRefIn:(PBGitRepository *)repository;
- (void)loadSignatureDetailsForCommit:(PBGitCommit *)commit;
- (void)signatureDetailsLoaded:(NSString *)details forOID:(GTOID *)oid;
- (void)signatureStatusChanged:(NSNotification *)notification;
@end

@interface PBSignatureTestCommit : PBGitCommit
@property (nonatomic, strong) GTOID *testOID;
@property (nonatomic, strong) XCTestExpectation *started;
@property (nonatomic, strong) dispatch_semaphore_t proceed;
@end

@implementation PBSignatureTestCommit
- (GTOID *)OID { return self.testOID; }
- (NSString *)signatureStatus
{
	return @"Verified";
}
- (NSString *)signatureDetails
{
	XCTAssertFalse([NSThread isMainThread]);
	[self.started fulfill];
	dispatch_semaphore_wait(self.proceed, dispatch_time(DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC));
	return @"verification details";
}
@end

@interface PBSignatureTestScript : NSObject
@property (nonatomic, strong) NSArray *arguments;
@property (nonatomic, copy) NSString *method;
@end

@implementation PBSignatureTestScript
- (id)callWebScriptMethod:(NSString *)method withArguments:(NSArray *)arguments
{
	XCTAssertTrue([NSThread isMainThread]);
	self.method = method;
	self.arguments = arguments;
	return nil;
}
@end

@interface PBSignatureTestController : PBWebHistoryController
@property (nonatomic, strong) PBSignatureTestScript *testScript;
@property (nonatomic, strong) XCTestExpectation *completed;
@end

@implementation PBSignatureTestController
- (WebScriptObject *)script { return (WebScriptObject *)self.testScript; }
- (void)signatureDetailsLoaded:(NSString *)details forOID:(GTOID *)oid
{
	[super signatureDetailsLoaded:details forOID:oid];
	[self.completed fulfill];
}
@end

@interface PBWebHistoryControllerCurrentRefTests : XCTestCase
@end

@implementation PBWebHistoryControllerCurrentRefTests

// A repository whose HEAD cannot be read answers nil, which is what a window
// left open over a checkout that has been removed or unmounted ends up holding.
- (PBGitRepository *)repositoryWithNoReadableHead
{
	PBGitRepository *repository = [[PBGitRepository alloc] init];
	XCTAssertNil([repository headRef], @"the fixture has to have no readable head for this to be the case under test");

	return repository;
}

- (void)testARepositoryWithNoReadableHeadNamesNoCurrentRefRatherThanNil
{
	XCTAssertEqualObjects([PBWebHistoryController nameOfCurrentRefIn:[self repositoryWithNoReadableHead]], @"");
}

// The name goes straight into the argument list the page is called with, and a
// nil there aborts the application rather than leaving the pane blank.
- (void)testTheArgumentsForACommitCanBeBuiltWhenHeadCannotBeRead
{
	PBGitRepository *repository = [self repositoryWithNoReadableHead];

	XCTAssertNoThrow((void)(@[ @"commit", [PBWebHistoryController nameOfCurrentRefIn:repository], @[] ]));
}

- (void)checkSignatureDetailsForChangedSelection:(BOOL)changedSelection
{
	PBSignatureTestController *controller = [[PBSignatureTestController alloc] init];
	controller.testScript = [[PBSignatureTestScript alloc] init];
	controller.completed = [self expectationWithDescription:@"verification completed"];

	PBSignatureTestCommit *commit = [[PBSignatureTestCommit alloc] init];
	commit.testOID = [GTOID oidWithSHA:@"1111111111111111111111111111111111111111"];
	commit.started = [self expectationWithDescription:@"verification started"];
	commit.proceed = dispatch_semaphore_create(0);
	[controller setValue:commit.OID forKey:@"currentOID"];

	[controller loadSignatureDetailsForCommit:commit];
	[self waitForExpectations:@[ commit.started ] timeout:1];
	if (changedSelection)
		[controller setValue:[GTOID oidWithSHA:@"2222222222222222222222222222222222222222"] forKey:@"currentOID"];
	dispatch_semaphore_signal(commit.proceed);
	[self waitForExpectations:@[ controller.completed ] timeout:1];
	if (changedSelection)
		XCTAssertNil(controller.testScript.arguments);
	else {
		XCTAssertEqualObjects(controller.testScript.method, @"loadSignatureDetails");
		XCTAssertEqualObjects(controller.testScript.arguments, (@[ @"verification details" ]));
	}
}

- (void)testSignatureDetailsLoadInBackgroundAndUpdateSelectedCommit
{
	[self checkSignatureDetailsForChangedSelection:NO];
}

- (void)testSignatureDetailsDoNotUpdateAChangedSelection
{
	[self checkSignatureDetailsForChangedSelection:YES];
}

- (void)testSignatureStatusUpdatesOnlyTheSelectedCommit
{
	PBSignatureTestController *controller = [[PBSignatureTestController alloc] init];
	controller.testScript = [[PBSignatureTestScript alloc] init];
	PBSignatureTestCommit *commit = [[PBSignatureTestCommit alloc] init];
	commit.testOID = [GTOID oidWithSHA:@"1111111111111111111111111111111111111111"];
	NSNotification *notification = [NSNotification notificationWithName:PBGitCommitSignatureStatusDidChangeNotification object:commit];

	[controller setValue:[GTOID oidWithSHA:@"2222222222222222222222222222222222222222"] forKey:@"currentOID"];
	[controller signatureStatusChanged:notification];
	XCTAssertNil(controller.testScript.arguments);

	[controller setValue:commit.OID forKey:@"currentOID"];
	[controller signatureStatusChanged:notification];
	XCTAssertEqualObjects(controller.testScript.method, @"loadSignatureStatus");
	XCTAssertEqualObjects(controller.testScript.arguments, (@[ @"Verified" ]));
}

@end
