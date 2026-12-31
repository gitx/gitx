#import <XCTest/XCTest.h>
#import "PBGitRef.h"

@interface PBGitRefTests : XCTestCase
@end

@implementation PBGitRefTests

- (void)testBranchAndTagNames
{
	PBGitRef *branch = [PBGitRef refFromString:@"refs/heads/feature/topic"];
	XCTAssertTrue(branch.isBranch);
	XCTAssertFalse(branch.isTag);
	XCTAssertEqualObjects(branch.type, @"head");
	XCTAssertEqualObjects(branch.refishType, kGitXBranchType);
	XCTAssertEqualObjects(branch.branchName, @"feature/topic");
	XCTAssertNil(branch.tagName);

	PBGitRef *tag = [PBGitRef refFromString:@"refs/tags/release/v1"];
	XCTAssertTrue(tag.isTag);
	XCTAssertFalse(tag.isBranch);
	XCTAssertEqualObjects(tag.type, @"tag");
	XCTAssertEqualObjects(tag.refishType, kGitXTagType);
	XCTAssertEqualObjects(tag.tagName, @"release/v1");
	XCTAssertNil(tag.branchName);
}

- (void)testRemoteAndRemoteBranchNames
{
	PBGitRef *remote = [PBGitRef refFromString:@"refs/remotes/origin"];
	XCTAssertTrue(remote.isRemote);
	XCTAssertFalse(remote.isRemoteBranch);
	XCTAssertEqualObjects(remote.remoteName, @"origin");
	XCTAssertNil(remote.remoteBranchName);
	XCTAssertEqualObjects(remote.refishType, kGitXRemoteType);

	PBGitRef *branch = [PBGitRef refFromString:@"refs/remotes/origin/feature/topic"];
	XCTAssertTrue(branch.isRemote);
	XCTAssertTrue(branch.isRemoteBranch);
	XCTAssertEqualObjects(branch.type, @"remote");
	XCTAssertEqualObjects(branch.remoteName, @"origin");
	XCTAssertEqualObjects(branch.remoteBranchName, @"feature/topic");
	XCTAssertEqualObjects(branch.remoteRef.ref, @"refs/remotes/origin");
	XCTAssertEqualObjects(branch.refishType, kGitXRemoteBranchType);
}

- (void)testStashAndUnknownReferences
{
	PBGitRef *stash = [PBGitRef refFromString:@"refs/stash@{2}"];
	XCTAssertTrue(stash.isStash);
	XCTAssertEqualObjects(stash.type, @"stash");
	XCTAssertEqualObjects(stash.refishType, kGitXStashType);
	XCTAssertEqualObjects(stash.shortName, @"stash@{2}");

	for (NSString *name in @[@"HEAD", @"refs/heads", @"", @"refs/remotes"]) {
		PBGitRef *ref = [PBGitRef refFromString:name];
		XCTAssertFalse(ref.isBranch);
		XCTAssertFalse(ref.isTag);
		XCTAssertFalse(ref.isRemote);
		XCTAssertFalse(ref.isStash);
		XCTAssertNil(ref.type);
		XCTAssertEqualObjects(ref.shortName, name);
	}
}

- (void)testEmptyRemoteComponentRemainsARecognizedRemote
{
	PBGitRef *remote = [PBGitRef refFromString:@"refs/remotes/"];
	XCTAssertTrue(remote.isRemote);
	XCTAssertFalse(remote.isRemoteBranch);
	XCTAssertEqualObjects(remote.remoteName, @"");
	XCTAssertEqualObjects(remote.shortName, @"");
}

@end
