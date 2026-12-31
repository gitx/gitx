#import <XCTest/XCTest.h>

#import "PBGitCommit.h"

@interface PBSVNTestRepository : NSObject
@property BOOL hasRemote;
@end

@implementation PBSVNTestRepository
- (BOOL)hasSVNRemote
{
	return self.hasRemote;
}
@end

@interface PBSVNTestCommitData : NSObject
@property (nonatomic, copy) NSString *message;
@property NSUInteger messageReads;
@end

@implementation PBSVNTestCommitData
- (NSString *)message
{
	self.messageReads++;
	return _message;
}
@end

@interface PBGitCommitSVNTests : XCTestCase
@property (nonatomic, strong) PBSVNTestRepository *repository;
@property (nonatomic, strong) PBSVNTestCommitData *commitData;
@end

@implementation PBGitCommitSVNTests

- (PBGitCommit *)commitWithMessage:(NSString *)message hasRemote:(BOOL)hasRemote
{
	self.repository = [PBSVNTestRepository new];
	self.repository.hasRemote = hasRemote;
	self.commitData = [PBSVNTestCommitData new];
	self.commitData.message = message;
	return [[PBGitCommit alloc] initWithRepository:(id)self.repository andCommit:(id)self.commitData];
}

- (void)testLastCompleteSVNRevisionIsUsed
{
	NSString *message = @"summary\n"
		@"git-svn-id: https://example.test/repo@12 uuid\n"
		@"git-svn-id: https://example.test/repo@345 uuid\n";
	XCTAssertEqualObjects([self commitWithMessage:message hasRemote:YES].SVNRevision, @"345");
}

- (void)testMissingOrMalformedRevisionReturnsNil
{
	XCTAssertNil([self commitWithMessage:nil hasRemote:YES].SVNRevision);
	XCTAssertNil([self commitWithMessage:@"git-svn-id: path@42" hasRemote:YES].SVNRevision);
	XCTAssertNil([self commitWithMessage:@"prefix git-svn-id: path@42 uuid" hasRemote:YES].SVNRevision);
}

- (void)testCommitMessageIsNotReadWithoutAnSVNRemote
{
	PBGitCommit *commit = [self commitWithMessage:@"git-svn-id: path@42 uuid" hasRemote:NO];
	XCTAssertNil(commit.SVNRevision);
	XCTAssertEqual(self.commitData.messageReads, 0u);
}

- (void)testRevisionAfterAnUnpairedSurrogateUsesUTF16Offsets
{
	unichar surrogate = 0xD800;
	NSString *prefix = [NSString stringWithCharacters:&surrogate length:1];
	NSString *message = [prefix stringByAppendingString:@"\ngit-svn-id: path@42 uuid"];
	XCTAssertEqualObjects([self commitWithMessage:message hasRemote:YES].SVNRevision, @"42");
}

@end
