//
//  PBGitRefLabelColorsTests.m
//  GitXTests
//

#import <XCTest/XCTest.h>
#import "PBGitRefLabelColors.h"

@interface PBGitRefLabelColorsTests : XCTestCase
@end

@implementation PBGitRefLabelColorsTests

- (void)testCSSColorsAreTheSharedRefLabelPalette
{
	NSDictionary<NSString *, NSString *> *expectedColors = @{
		@"head" : @"#9ae284",
		@"remote" : @"#a2cfef",
		@"tag" : @"#fced6f",
		@"worktree" : @"#8fe0d5",
		@"currentBranch" : @"#fca64f"
	};

	XCTAssertEqualObjects([PBGitRefLabelColors CSSColors], expectedColors);
}

- (void)assertColorForType:(NSString *)type red:(NSUInteger)red green:(NSUInteger)green blue:(NSUInteger)blue
{
	NSColor *color = [PBGitRefLabelColors colorForRefType:type];

	XCTAssertEqualWithAccuracy(color.redComponent, (double)red / 255.0, 0.0001);
	XCTAssertEqualWithAccuracy(color.greenComponent, (double)green / 255.0, 0.0001);
	XCTAssertEqualWithAccuracy(color.blueComponent, (double)blue / 255.0, 0.0001);
	XCTAssertEqualWithAccuracy(color.alphaComponent, 1.0, 0.0001);
}

- (void)testRefTypesDecodeTheirHexColors
{
	[self assertColorForType:@"head" red:0x9a green:0xe2 blue:0x84];
	[self assertColorForType:@"remote" red:0xa2 green:0xcf blue:0xef];
	[self assertColorForType:@"tag" red:0xfc green:0xed blue:0x6f];
	[self assertColorForType:@"worktree" red:0x8f green:0xe0 blue:0xd5];
	[self assertColorForType:@"currentBranch" red:0xfc green:0xa6 blue:0x4f];
}

- (void)testBranchColorHelpersMatchThePalette
{
	XCTAssertEqualObjects([PBGitRefLabelColors currentBranchColor],
						  [PBGitRefLabelColors colorForRefType:@"currentBranch"]);
	XCTAssertEqualObjects([PBGitRefLabelColors worktreeBranchColor],
						  [PBGitRefLabelColors colorForRefType:@"worktree"]);
}

- (void)testUnknownAndNilRefTypesFallBackToYellow
{
	XCTAssertEqualObjects([PBGitRefLabelColors colorForRefType:@"unknown"], [NSColor yellowColor]);
	XCTAssertEqualObjects([PBGitRefLabelColors colorForRefType:nil], [NSColor yellowColor]);
}

@end
