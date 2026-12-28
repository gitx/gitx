//
//  PBEasyFSTests.m
//  GitXTests
//

#import <XCTest/XCTest.h>
#import "PBEasyFS.h"

@interface PBEasyFSTests : XCTestCase
@property (nonatomic, strong) NSMutableArray<NSString *> *temporaryDirectories;
@end

@implementation PBEasyFSTests

- (void)setUp
{
	[super setUp];
	self.temporaryDirectories = [NSMutableArray array];
}

- (void)tearDown
{
	for (NSString *path in self.temporaryDirectories) {
		[[NSFileManager defaultManager] removeItemAtPath:path error:nil];
	}
	[super tearDown];
}

- (void)testCreatesUniqueTemporaryDirectoriesWithTheRequestedPrefix
{
	NSString *prefix = @"PBEasyFS-test-";
	NSString *firstPath = [PBEasyFS tmpDirWithPrefix:prefix];
	NSString *secondPath = [PBEasyFS tmpDirWithPrefix:prefix];

	XCTAssertNotNil(firstPath);
	XCTAssertNotNil(secondPath);
	if (!firstPath || !secondPath)
		return;

	[self.temporaryDirectories addObjectsFromArray:@[ firstPath, secondPath ]];

	BOOL firstIsDirectory = NO;
	BOOL secondIsDirectory = NO;
	XCTAssertTrue([firstPath hasPrefix:[NSTemporaryDirectory() stringByAppendingString:prefix]]);
	XCTAssertTrue([secondPath hasPrefix:[NSTemporaryDirectory() stringByAppendingString:prefix]]);
	XCTAssertTrue([[NSFileManager defaultManager] fileExistsAtPath:firstPath isDirectory:&firstIsDirectory]);
	XCTAssertTrue(firstIsDirectory);
	XCTAssertTrue([[NSFileManager defaultManager] fileExistsAtPath:secondPath isDirectory:&secondIsDirectory]);
	XCTAssertTrue(secondIsDirectory);
	XCTAssertNotEqualObjects(firstPath, secondPath);
}

- (void)testReturnsNilWhenThePrefixHasNoCreatableParent
{
	NSString *prefix = [NSString stringWithFormat:@"PBEasyFS-missing-%@/", [NSUUID UUID].UUIDString];
	NSString *parentPath = [NSTemporaryDirectory() stringByAppendingString:prefix];

	XCTAssertFalse([[NSFileManager defaultManager] fileExistsAtPath:parentPath]);
	XCTAssertNil([PBEasyFS tmpDirWithPrefix:prefix]);
}

@end
