#import <XCTest/XCTest.h>
#import "PBGitStash.h"
#import "PBGitCommit.h"
#import "PBGitRef.h"
#import "PBGitRepository.h"
#import "PBSourceViewGitStashItem.h"

@interface PBStashTestCommit : NSObject
@property (nonatomic, copy) NSArray *parents;
@property (nonatomic) NSUInteger parentReads;
@end
@implementation PBStashTestCommit
- (NSArray *)parents
{
	self.parentReads++;
	return _parents;
}
@end

@interface PBStashTestGTRepository : NSObject
@property (nonatomic, strong) PBStashTestCommit *commit;
@property (nonatomic, strong) GTOID *requestedOID;
@property (nonatomic) GTObjectType requestedType;
@end
@implementation PBStashTestGTRepository
- (GTObject *)lookUpObjectByOID:(GTOID *)oid objectType:(GTObjectType)type error:(NSError **)error
{
	self.requestedOID = oid;
	self.requestedType = type;
	return (GTObject *)self.commit;
}
@end

@interface PBStashTestRepository : PBGitRepository
@property (nonatomic, strong) PBStashTestGTRepository *testGTRepository;
@end
@implementation PBStashTestRepository
- (GTRepository *)gtRepo
{
	return (GTRepository *)self.testGTRepository;
}
@end

@interface PBGitStashTests : XCTestCase
@end
@implementation PBGitStashTests

- (void)testStashRetainsCommitParentsAndReference
{
	PBStashTestCommit *ancestor = [[PBStashTestCommit alloc] init];
	PBStashTestCommit *index = [[PBStashTestCommit alloc] init];
	PBStashTestCommit *commit = [[PBStashTestCommit alloc] init];
	commit.parents = @[ ancestor, index ];
	PBStashTestGTRepository *gtRepo = [[PBStashTestGTRepository alloc] init];
	gtRepo.commit = commit;
	PBStashTestRepository *repo = [[PBStashTestRepository alloc] init];
	repo.testGTRepository = gtRepo;
	GTOID *oid = [GTOID oidWithSHA:@"0000000000000000000000000000000000000001"];
	NSMutableString *message = [NSMutableString stringWithString:@"work in progress"];

	PBGitStash *stash = [[PBGitStash alloc] initWithRepository:repo stashOID:oid index:3 message:message];

	XCTAssertEqual(gtRepo.requestedOID, oid);
	XCTAssertEqual(gtRepo.requestedType, GTObjectTypeCommit);
	XCTAssertEqual(commit.parentReads, 1u);
	XCTAssertEqual(stash.commit.gtCommit, (GTCommit *)commit);
	XCTAssertEqual(stash.indexCommit.gtCommit, (GTCommit *)index);
	XCTAssertEqual(stash.ancestorCommit.gtCommit, (GTCommit *)ancestor);
	XCTAssertEqual(stash.message, message);
	[message appendString:@"!"];
	XCTAssertEqualObjects(stash.description, @"stash@{3}: work in progress!");
	XCTAssertEqualObjects(stash.ref.ref, @"refs/stash@{3}");
	XCTAssertEqualObjects([PBSourceViewGitStashItem itemWithStash:stash].title, @"@{3}: work in progress!");
}

- (void)testACommitWithTooFewParentsRaisesAnException
{
	PBStashTestCommit *commit = [[PBStashTestCommit alloc] init];
	commit.parents = @[ [[PBStashTestCommit alloc] init] ];
	PBStashTestGTRepository *gtRepo = [[PBStashTestGTRepository alloc] init];
	gtRepo.commit = commit;
	PBStashTestRepository *repo = [[PBStashTestRepository alloc] init];
	repo.testGTRepository = gtRepo;
	GTOID *oid = [GTOID oidWithSHA:@"0000000000000000000000000000000000000001"];

	XCTAssertThrowsSpecificNamed([[PBGitStash alloc] initWithRepository:repo stashOID:oid index:0 message:@"m"],
								 NSException, NSRangeException);
}

- (void)testMissingCommitAndMessageKeepObjectiveCNullBehavior
{
	PBStashTestRepository *repo = [[PBStashTestRepository alloc] init];
	repo.testGTRepository = [[PBStashTestGTRepository alloc] init];
	GTOID *oid = [GTOID oidWithSHA:@"0000000000000000000000000000000000000001"];
	PBGitStash *stash = [[PBGitStash alloc] initWithRepository:repo stashOID:oid index:-1 message:nil];

	XCTAssertNil(stash.message);
	XCTAssertNil(stash.commit.gtCommit);
	XCTAssertNil(stash.indexCommit.gtCommit);
	XCTAssertNil(stash.ancestorCommit.gtCommit);
	XCTAssertEqualObjects(stash.description, @"stash@{-1}: (null)");
	XCTAssertEqualObjects(stash.ref.ref, @"refs/stash@{-1}");
}

@end
