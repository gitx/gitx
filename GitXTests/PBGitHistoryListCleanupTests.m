//
//  PBGitHistoryListCleanupTests.m
//  GitXTests
//

#import <XCTest/XCTest.h>
#import "PBGitHistoryList.h"
#import "PBGitHistoryGrapher.h"
#import "PBGitGrapher.h"
#import "PBGitCommit.h"
#import <ObjectiveGit/ObjectiveGit.h>

@interface PBHistoryGrapherTestCommit : PBGitCommit
@property (nonatomic, strong) GTOID *testOID;
@property (nonatomic, copy) NSArray<GTOID *> *testParents;
@end

@implementation PBHistoryGrapherTestCommit
- (GTOID *)OID
{
	return self.testOID;
}
- (NSArray<GTOID *> *)parents
{
	return self.testParents;
}
@end

@interface PBHistoryGrapherTestDecorator : PBGitGrapher
@property (nonatomic, strong) NSMutableArray<PBGitCommit *> *decorated;
@end

@implementation PBHistoryGrapherTestDecorator
- (instancetype)init
{
	self = [super init];
	if (self)
		_decorated = [NSMutableArray array];
	return self;
}
- (void)decorateCommit:(PBGitCommit *)commit
{
	[self.decorated addObject:commit];
}
@end

@interface PBHistoryGrapherTestDelegate : NSObject <PBGitHistoryGrapherDelegate>
@property (nonatomic, strong) NSMutableArray<NSDictionary *> *batches;
@property (nonatomic, strong) XCTestExpectation *finished;
@end

@implementation PBHistoryGrapherTestDelegate
- (instancetype)init
{
	self = [super init];
	if (self)
		_batches = [NSMutableArray array];
	return self;
}
- (void)updateCommitsFromGrapher:(NSDictionary *)commitData
{
	XCTAssertTrue(NSThread.isMainThread);
	[self.batches addObject:commitData];
}
- (void)finishedGraphing
{
	XCTAssertTrue(NSThread.isMainThread);
	[self.finished fulfill];
}
@end

@interface PBGitHistoryListCleanupTests : XCTestCase
@end

@implementation PBGitHistoryListCleanupTests

- (PBHistoryGrapherTestCommit *)commitWithDigit:(NSUInteger)digit parents:(NSArray<GTOID *> *)parents
{
	PBHistoryGrapherTestCommit *commit = [[PBHistoryGrapherTestCommit alloc] init];
	commit.testOID = [GTOID oidWithSHA:[NSString stringWithFormat:@"%040lu", (unsigned long)digit]];
	commit.testParents = parents;
	return commit;
}

- (void)testGrapherFollowsParentsAcrossCallsAndPreservesQueue
{
	PBHistoryGrapherTestCommit *root = [self commitWithDigit:1 parents:@[]];
	PBHistoryGrapherTestCommit *head = [self commitWithDigit:2 parents:@[ root.OID ]];
	PBHistoryGrapherTestCommit *unrelated = [self commitWithDigit:3 parents:@[]];
	NSOperationQueue *queue = [[NSOperationQueue alloc] init];
	PBHistoryGrapherTestDelegate *delegate = [[PBHistoryGrapherTestDelegate alloc] init];
	PBHistoryGrapherTestDecorator *decorator = [[PBHistoryGrapherTestDecorator alloc] init];
	PBGitHistoryGrapher *grapher = [[PBGitHistoryGrapher alloc] initWithBaseCommits:[NSSet setWithObject:head.OID] viewAllBranches:NO queue:queue delegate:delegate];
	[grapher setValue:decorator forKey:@"grapher"];

	delegate.finished = [self expectationWithDescription:@"first batch finished"];
	[grapher graphCommits:@[ unrelated, head ]];
	[self waitForExpectations:@[ delegate.finished ] timeout:1];
	delegate.finished = [self expectationWithDescription:@"second batch finished"];
	[grapher graphCommits:@[ root ]];
	[self waitForExpectations:@[ delegate.finished ] timeout:1];

	XCTAssertEqualObjects(decorator.decorated, (@[ head, root ]));
	XCTAssertEqual(delegate.batches.count, 2u);
	XCTAssertEqual(delegate.batches[0][kCurrentQueueKey], queue);
	XCTAssertEqual(delegate.batches[1][kCurrentQueueKey], queue);
	XCTAssertEqualObjects(delegate.batches[0][kNewCommitsKey], (@[ head ]));
	XCTAssertEqualObjects(delegate.batches[1][kNewCommitsKey], (@[ root ]));
}

- (void)testGrapherIncludesAllBranchesAndIgnoresEmptyInput
{
	PBHistoryGrapherTestCommit *first = [self commitWithDigit:1 parents:@[]];
	PBHistoryGrapherTestCommit *second = [self commitWithDigit:2 parents:@[]];
	NSOperationQueue *queue = [[NSOperationQueue alloc] init];
	PBHistoryGrapherTestDelegate *delegate = [[PBHistoryGrapherTestDelegate alloc] init];
	PBHistoryGrapherTestDecorator *decorator = [[PBHistoryGrapherTestDecorator alloc] init];
	PBGitHistoryGrapher *grapher = [[PBGitHistoryGrapher alloc] initWithBaseCommits:[NSSet set] viewAllBranches:YES queue:queue delegate:delegate];
	[grapher setValue:decorator forKey:@"grapher"];

	[grapher graphCommits:@[]];
	delegate.finished = [self expectationWithDescription:@"nonempty batch finished"];
	[grapher graphCommits:@[ first, second ]];
	[self waitForExpectations:@[ delegate.finished ] timeout:1];

	XCTAssertEqualObjects(decorator.decorated, (@[ first, second ]));
	XCTAssertEqual(delegate.batches.count, 1u);
	XCTAssertEqualObjects(delegate.batches.firstObject[kNewCommitsKey], (@[ first, second ]));
}

- (void)testFilteredGrapherSendsAnEmptyBatchForUnmatchedCommits
{
	PBHistoryGrapherTestCommit *commit = [self commitWithDigit:1 parents:@[]];
	NSOperationQueue *queue = [[NSOperationQueue alloc] init];
	PBHistoryGrapherTestDelegate *delegate = [[PBHistoryGrapherTestDelegate alloc] init];
	delegate.finished = [self expectationWithDescription:@"empty batch finished"];
	PBGitHistoryGrapher *grapher = [[PBGitHistoryGrapher alloc] initWithBaseCommits:[NSSet set] viewAllBranches:NO queue:queue delegate:delegate];

	[grapher graphCommits:@[ commit ]];
	[self waitForExpectations:@[ delegate.finished ] timeout:1];

	XCTAssertEqual(delegate.batches.count, 1u);
	XCTAssertEqualObjects(delegate.batches.firstObject[kNewCommitsKey], @[]);
}

// -cleanup cancels the walk and the graph queue, and cancelled operations never
// run the completion blocks that would have called -finishedGraphing. A list
// that has been told to stop is not updating any more, so it has to say so:
// anything waiting for the flag to clear is otherwise waiting for a callback
// that is never coming. The flag is set by hand here because the invariant is
// about what -cleanup leaves behind, not about how the walk got started.
- (void)testACleanedUpListReportsThatItHasStoppedUpdating
{
	PBGitHistoryList *list = [[PBGitHistoryList alloc] initWithRepository:nil];

	list.isUpdating = YES;
	[list cleanup];

	XCTAssertFalse(list.isUpdating, @"a list that was cleaned up still claims to be updating");
}

@end
