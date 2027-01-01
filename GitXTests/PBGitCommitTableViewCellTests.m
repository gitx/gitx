//
//  PBGitCommitTableViewCellTests.m
//  GitXTests
//

#import <XCTest/XCTest.h>

#import "PBGitCommitTableViewCell.h"

@interface PBGitCommitTableViewCellTests : XCTestCase
@end

@implementation PBGitCommitTableViewCellTests

- (void)testEmphasizedBackgroundUsesWhiteText
{
	PBGitCommitTableViewCell *cell = [[PBGitCommitTableViewCell alloc] initWithFrame:NSZeroRect];
	NSTextField *textField = [[NSTextField alloc] initWithFrame:NSZeroRect];
	cell.textField = textField;

	[cell setBackgroundStyle:NSBackgroundStyleEmphasized];

	XCTAssertEqualObjects(textField.textColor, NSColor.whiteColor);
	XCTAssertEqual(cell.backgroundStyle, NSBackgroundStyleEmphasized);
}

- (void)testNormalBackgroundUsesLabelColor
{
	PBGitCommitTableViewCell *cell = [[PBGitCommitTableViewCell alloc] initWithFrame:NSZeroRect];
	NSTextField *textField = [[NSTextField alloc] initWithFrame:NSZeroRect];
	cell.textField = textField;

	[cell setBackgroundStyle:NSBackgroundStyleNormal];

	XCTAssertEqualObjects(textField.textColor, NSColor.labelColor);
	XCTAssertEqual(cell.backgroundStyle, NSBackgroundStyleNormal);
}

@end
