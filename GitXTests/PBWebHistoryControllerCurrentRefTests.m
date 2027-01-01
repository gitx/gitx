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
- (void)changeContentTo:(NSArray *)commits;
- (void)commitSummaryLoaded:(NSString *)summary forOID:(GTOID *)oid;
- (void)preferencesChanged;
@end

@interface PBSignatureTestCommit : PBGitCommit
@property (nonatomic, strong) GTOID *testOID;
@property (nonatomic, strong) XCTestExpectation *started;
@property (nonatomic, strong) dispatch_semaphore_t proceed;
@property (nonatomic, copy) NSString *detailsToReturn;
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
	return self.detailsToReturn ?: @"verification details";
}
@end

@interface PBSignatureTestScript : NSObject
@property (nonatomic, strong) NSArray *arguments;
@property (nonatomic, copy) NSString *method;
@property (nonatomic, copy) void (^callHandler)(NSString *, NSArray *);
@end

@implementation PBSignatureTestScript
- (id)callWebScriptMethod:(NSString *)method withArguments:(NSArray *)arguments
{
	XCTAssertTrue([NSThread isMainThread]);
	self.method = method;
	self.arguments = arguments;
	if (self.callHandler) self.callHandler(method, arguments);
	return nil;
}
@end

@interface PBHistoryContentProbe : PBWebHistoryController
@property (nonatomic, strong) id shownCommit;
@property NSUInteger multipleSelections;
@end
@implementation PBHistoryContentProbe
- (void)changeContentToCommit:(id)commit { self.shownCommit = commit; }
- (void)changeContentToMultipleSelectionMessage { self.multipleSelections++; }
@end

@interface PBHistoryScriptViewProbe : NSObject
@property (nonatomic, strong) PBSignatureTestScript *windowScriptObject;
@end
@implementation PBHistoryScriptViewProbe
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
	[self waitForExpectations:@[ commit.started ] timeout:5];
	if (changedSelection)
		[controller setValue:[GTOID oidWithSHA:@"2222222222222222222222222222222222222222"] forKey:@"currentOID"];
	dispatch_semaphore_signal(commit.proceed);
	[self waitForExpectations:@[ controller.completed ] timeout:5];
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

- (void)testOnlyTheNewestSignatureRequestForTheSameCommitIsDelivered
{
	PBSignatureTestController *controller = [PBSignatureTestController new];
	controller.testScript = [PBSignatureTestScript new];
	controller.completed = [self expectationWithDescription:@"latest signature delivered"];
	controller.completed.assertForOverFulfill = YES;
	GTOID *oid = [GTOID oidWithSHA:@"1111111111111111111111111111111111111111"];
	[controller setValue:oid forKey:@"currentOID"];
	PBSignatureTestCommit *first = [PBSignatureTestCommit new];
	first.testOID = oid;
	first.detailsToReturn = @"old";
	first.started = [self expectationWithDescription:@"first request started"];
	first.proceed = dispatch_semaphore_create(0);
	PBSignatureTestCommit *second = [PBSignatureTestCommit new];
	second.testOID = oid;
	second.detailsToReturn = @"new";
	second.started = [self expectationWithDescription:@"second request started"];
	second.proceed = dispatch_semaphore_create(0);
	[controller loadSignatureDetailsForCommit:first];
	[self waitForExpectations:@[ first.started ] timeout:5];
	[controller loadSignatureDetailsForCommit:second];
	[self waitForExpectations:@[ second.started ] timeout:5];
	controller.testScript.callHandler = ^(NSString *method, NSArray *arguments) {
		XCTAssertEqualObjects(method, @"loadSignatureDetails");
		XCTAssertEqualObjects(arguments, (@[ @"new" ]));
	};
	dispatch_semaphore_signal(first.proceed);
	dispatch_semaphore_signal(second.proceed);
	[self waitForExpectations:@[ controller.completed ] timeout:5];
	XCTAssertEqualObjects(controller.testScript.arguments, (@[ @"new" ]));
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

- (void)testSelectionChangesOnlyWhenContentIsLoaded
{
	PBHistoryContentProbe *controller = [PBHistoryContentProbe new];
	id first = [NSObject new];
	id second = [NSObject new];
	[controller changeContentTo:@[ first ]];
	XCTAssertNil(controller.shownCommit);
	[controller setValue:@YES forKey:@"finishedLoading"];
	[controller changeContentTo:nil];
	[controller changeContentTo:@[]];
	XCTAssertNil(controller.shownCommit);
	[controller changeContentTo:@[ first ]];
	XCTAssertEqual(controller.shownCommit, first);
	[controller changeContentTo:@[ first, second ]];
	XCTAssertEqual(controller.multipleSelections, 1u);
}

- (void)testSummaryIsSentOnlyForTheCurrentCommitAndRejectsNilPayload
{
	PBWebHistoryController *controller = [PBWebHistoryController new];
	PBHistoryScriptViewProbe *view = [PBHistoryScriptViewProbe new];
	view.windowScriptObject = [PBSignatureTestScript new];
	controller.view = (WebView *)view;
	GTOID *current = [GTOID oidWithSHA:@"1111111111111111111111111111111111111111"];
	GTOID *other = [GTOID oidWithSHA:@"2222222222222222222222222222222222222222"];
	[controller setValue:current forKey:@"currentOID"];
	[controller commitSummaryLoaded:@"ignored" forOID:other];
	XCTAssertNil(view.windowScriptObject.arguments);
	unichar characters[] = { 'x', 0xD800 };
	NSString *summary = [NSString stringWithCharacters:characters length:2];
	[controller commitSummaryLoaded:summary forOID:current];
	XCTAssertEqualObjects(view.windowScriptObject.method, @"loadCommitDiff");
	XCTAssertEqual(view.windowScriptObject.arguments.firstObject, summary);
	XCTAssertThrows([controller commitSummaryLoaded:nil forOID:current]);
}

- (void)testSignatureDetailsRejectNilOnlyForTheCurrentCommit
{
	PBSignatureTestController *controller = [PBSignatureTestController new];
	controller.testScript = [PBSignatureTestScript new];
	GTOID *current = [GTOID oidWithSHA:@"1111111111111111111111111111111111111111"];
	GTOID *other = [GTOID oidWithSHA:@"2222222222222222222222222222222222222222"];
	[controller setValue:current forKey:@"currentOID"];
	XCTAssertNoThrow([controller signatureDetailsLoaded:nil forOID:other]);
	XCTAssertThrows([controller signatureDetailsLoaded:nil forOID:current]);
}

- (void)testPreferenceChangeSchedulesScriptUpdateOnTheMainThread
{
	PBSignatureTestController *controller = [PBSignatureTestController new];
	controller.testScript = [PBSignatureTestScript new];
	XCTestExpectation *called = [self expectationWithDescription:@"script update"];
	controller.testScript.callHandler = ^(NSString *method, NSArray *arguments) {
		XCTAssertTrue(NSThread.isMainThread);
		XCTAssertEqualObjects(method, @"enableFeatures");
		XCTAssertNil(arguments);
		[called fulfill];
	};
	dispatch_async(dispatch_get_global_queue(QOS_CLASS_DEFAULT, 0), ^{
		[controller preferencesChanged];
	});
	[self waitForExpectations:@[ called ] timeout:5];
}

@end
