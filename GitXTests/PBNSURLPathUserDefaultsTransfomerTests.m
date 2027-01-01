//
//  PBNSURLPathUserDefaultsTransfomerTests.m
//  GitXTests
//

#import <XCTest/XCTest.h>
#import "PBNSURLPathUserDefaultsTransfomer.h"

@interface PBNSURLPathUserDefaultsTransfomerTests : XCTestCase
@property (nonatomic, strong) PBNSURLPathUserDefaultsTransfomer *transformer;
@end

@implementation PBNSURLPathUserDefaultsTransfomerTests

- (void)setUp
{
	[super setUp];
	self.transformer = [[PBNSURLPathUserDefaultsTransfomer alloc] init];
}

- (void)testDeclaresNSURLAndAllowsReverseTransformation
{
	XCTAssertEqual([PBNSURLPathUserDefaultsTransfomer transformedValueClass], [NSURL class]);
	XCTAssertTrue([PBNSURLPathUserDefaultsTransfomer allowsReverseTransformation]);
}

- (void)testTransformsAbsolutePathsToFileURLsAndBack
{
	NSString *path = @"/tmp/gitx-user-defaults-test";
	NSURL *url = [self.transformer transformedValue:path];

	XCTAssertTrue(url.isFileURL);
	XCTAssertEqualObjects(url.path, path);
	XCTAssertEqualObjects([self.transformer reverseTransformedValue:url], path);
}

- (void)testNilValuesRemainNilInBothDirections
{
	XCTAssertNil([self.transformer transformedValue:nil]);
	XCTAssertNil([self.transformer reverseTransformedValue:nil]);
}

@end
