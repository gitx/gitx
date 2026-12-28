//
//  NSColorRGBTests.m
//  GitXTests
//

#import <XCTest/XCTest.h>

#import "NSColor+RGB.h"

@interface NSColorRGBTests : XCTestCase
@end

@implementation NSColorRGBTests

- (void)testRGBComponentsAreScaledToUnitInterval
{
	NSColor *color = [NSColor colorWithR:0 G:127 B:255];

	XCTAssertEqualWithAccuracy(color.redComponent, 0.0, 0.001);
	XCTAssertEqualWithAccuracy(color.greenComponent, 127.0 / 255.0, 0.001);
	XCTAssertEqualWithAccuracy(color.blueComponent, 1.0, 0.001);
	XCTAssertEqualWithAccuracy(color.alphaComponent, 1.0, 0.001);
}

- (void)testBlackAndWhiteCoverTheComponentBoundaries
{
	NSColor *black = [NSColor colorWithR:0 G:0 B:0];
	NSColor *white = [NSColor colorWithR:255 G:255 B:255];

	XCTAssertEqualWithAccuracy(black.redComponent, 0.0, 0.001);
	XCTAssertEqualWithAccuracy(black.greenComponent, 0.0, 0.001);
	XCTAssertEqualWithAccuracy(black.blueComponent, 0.0, 0.001);
	XCTAssertEqualWithAccuracy(white.redComponent, 1.0, 0.001);
	XCTAssertEqualWithAccuracy(white.greenComponent, 1.0, 0.001);
	XCTAssertEqualWithAccuracy(white.blueComponent, 1.0, 0.001);
}

@end
