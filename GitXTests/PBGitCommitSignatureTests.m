//
//  PBGitCommitSignatureTests.m
//  GitX
//

#import <XCTest/XCTest.h>
#import "PBGitCommit.h"

@interface PBGitCommit (SignatureTesting)
+ (NSString *)signatureStatusForGitCode:(nullable NSString *)statusCode signaturePresence:(nullable NSNumber *)signaturePresence;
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

@end
