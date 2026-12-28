#import <XCTest/XCTest.h>

#import "PBHistorySearchMode.h"

@interface PBHistorySearchModeTests : XCTestCase
@end

@implementation PBHistorySearchModeTests

- (void)testValidSearchModesArePreserved
{
	for (NSInteger mode = PBHistorySearchModeBasic; mode < PBHistorySearchModeMax; mode++)
		XCTAssertEqual(PBSearchModeForInteger(mode), mode);
}

- (void)testInvalidSearchModesFallBackToBasic
{
	NSArray<NSNumber *> *invalidModes = @[ @(NSIntegerMin), @(-1), @(0), @(PBHistorySearchModeMax), @(NSIntegerMax) ];
	for (NSNumber *mode in invalidModes)
		XCTAssertEqual(PBSearchModeForInteger(mode.integerValue), PBHistorySearchModeBasic);
}

@end
