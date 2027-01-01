//
//  PBSidebarBadgeRefreshTests.m
//  GitXTests
//

#import <XCTest/XCTest.h>

#import "PBSidebarTableViewCell.h"

// The checked-out badge is a bitmap baked from the window's main state, so a
// cell configured before its window becomes main keeps the inactive colour
// until something unrelated happens to rebuild it. -updateCheckmarkImage
// assigns a freshly built NSImage every time it runs, so a new instance is
// what tells these tests the cell noticed the change.

@interface PBSidebarBadgeRefreshTests : XCTestCase
@end

@implementation PBSidebarBadgeRefreshTests

- (NSWindow *)window
{
	return [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, 320, 240)
									   styleMask:NSWindowStyleMaskTitled
										 backing:NSBackingStoreBuffered
										   defer:NO];
}

- (PBSidebarTableViewCell *)checkedOutCellInWindow:(NSWindow *)window
{
	PBSidebarTableViewCell *cell = [[PBSidebarTableViewCell alloc] initWithFrame:NSMakeRect(0, 0, 160, 20)];
	NSImageView *imageView = [[NSImageView alloc] initWithFrame:NSMakeRect(0, 0, 20, 20)];

	// The outlet is weak, so the image view has to be held by the view tree.
	[cell setValue:imageView forKey:@"checkedOutImageView"];
	[cell addSubview:imageView];

	[[window contentView] addSubview:cell];
	cell.isCheckedOut = YES;

	return cell;
}

- (NSImage *)badgeOfCell:(PBSidebarTableViewCell *)cell
{
	return [(NSImageView *)[cell valueForKey:@"checkedOutImageView"] image];
}

- (void)testBadgeIsRebuiltWhenTheWindowBecomesMain
{
	NSWindow *window = [self window];
	PBSidebarTableViewCell *cell = [self checkedOutCellInWindow:window];

	NSImage *before = [self badgeOfCell:cell];
	XCTAssertNotNil(before, @"a checked-out cell should carry a badge");

	[[NSNotificationCenter defaultCenter] postNotificationName:NSWindowDidBecomeMainNotification
														object:window];

	XCTAssertFalse([self badgeOfCell:cell] == before,
				   @"the badge should be rebuilt when the window becomes main");
}

- (void)testBadgeIsRebuiltWhenTheWindowResignsMain
{
	NSWindow *window = [self window];
	PBSidebarTableViewCell *cell = [self checkedOutCellInWindow:window];

	NSImage *before = [self badgeOfCell:cell];
	XCTAssertNotNil(before, @"a checked-out cell should carry a badge");

	[[NSNotificationCenter defaultCenter] postNotificationName:NSWindowDidResignMainNotification
														object:window];

	XCTAssertFalse([self badgeOfCell:cell] == before,
				   @"the badge should be rebuilt when the window resigns main");
}

- (void)testAnotherWindowChangingStateLeavesTheBadgeAlone
{
	NSWindow *window = [self window];
	PBSidebarTableViewCell *cell = [self checkedOutCellInWindow:window];

	NSImage *before = [self badgeOfCell:cell];
	XCTAssertNotNil(before, @"a checked-out cell should carry a badge");

	[[NSNotificationCenter defaultCenter] postNotificationName:NSWindowDidBecomeMainNotification
														object:[self window]];

	XCTAssertTrue([self badgeOfCell:cell] == before,
				  @"a different window becoming main should not touch this badge");
}

- (void)testMovingBetweenWindowsReplacesObservation
{
	NSWindow *first = [self window];
	NSWindow *second = [self window];
	PBSidebarTableViewCell *cell = [self checkedOutCellInWindow:first];

	[second.contentView addSubview:cell];
	NSImage *afterMove = [self badgeOfCell:cell];
	[[NSNotificationCenter defaultCenter] postNotificationName:NSWindowDidBecomeMainNotification object:first];
	XCTAssertEqual([self badgeOfCell:cell], afterMove);

	[[NSNotificationCenter defaultCenter] postNotificationName:NSWindowDidBecomeMainNotification object:second];
	XCTAssertNotEqual([self badgeOfCell:cell], afterMove);

	[cell removeFromSuperview];
	NSImage *afterRemoval = [self badgeOfCell:cell];
	[[NSNotificationCenter defaultCenter] postNotificationName:NSWindowDidResignMainNotification object:second];
	XCTAssertEqual([self badgeOfCell:cell], afterRemoval);
}

- (void)testCheckmarkTakesPrecedenceOverLockAndTransitionsBack
{
	NSWindow *window = [self window];
	PBSidebarTableViewCell *cell = [self checkedOutCellInWindow:window];
	NSImageView *badge = [cell valueForKey:@"checkedOutImageView"];

	cell.isLocked = YES;
	XCTAssertFalse(badge.isHidden);
	XCTAssertNotNil(badge.image);
	XCTAssertNil(badge.contentTintColor);

	cell.isCheckedOut = NO;
	XCTAssertFalse(badge.isHidden);
	XCTAssertNotNil(badge.image);
	XCTAssertNotNil(badge.contentTintColor);

	cell.isLocked = NO;
	XCTAssertTrue(badge.isHidden);
	XCTAssertNil(badge.image);
	XCTAssertNil(badge.contentTintColor);
}

- (void)testUnavailableStateDimsAndRestoresEveryPartOfTheCell
{
	NSWindow *window = [self window];
	PBSidebarTableViewCell *cell = [self checkedOutCellInWindow:window];
	NSTextField *text = [[NSTextField alloc] initWithFrame:cell.bounds];
	NSImageView *image = [[NSImageView alloc] initWithFrame:cell.bounds];
	[cell addSubview:text];
	[cell addSubview:image];
	cell.textField = text;
	cell.imageView = image;
	NSImageView *badge = [cell valueForKey:@"checkedOutImageView"];

	cell.isUnavailable = YES;
	XCTAssertEqualObjects(text.textColor, NSColor.tertiaryLabelColor);
	XCTAssertEqualWithAccuracy(image.alphaValue, 0.5, 0.001);
	XCTAssertEqualWithAccuracy(badge.alphaValue, 0.5, 0.001);

	cell.isUnavailable = NO;
	XCTAssertEqualObjects(text.textColor, NSColor.labelColor);
	XCTAssertEqualWithAccuracy(image.alphaValue, 1.0, 0.001);
	XCTAssertEqualWithAccuracy(badge.alphaValue, 1.0, 0.001);
}

- (void)testUnavailableStateBeforeImageOutletIsConnected
{
	NSWindow *window = [self window];
	PBSidebarTableViewCell *cell = [self checkedOutCellInWindow:window];
	NSImageView *badge = [cell valueForKey:@"checkedOutImageView"];

	cell.isUnavailable = YES;
	XCTAssertEqualWithAccuracy(badge.alphaValue, 0.0, 0.001);
	cell.isUnavailable = NO;
	XCTAssertEqualWithAccuracy(badge.alphaValue, 0.0, 0.001);
}

- (void)testBooleanPropertiesRemainAccessibleThroughKVC
{
	PBSidebarTableViewCell *cell = [[PBSidebarTableViewCell alloc] initWithFrame:NSZeroRect];
	for (NSString *key in @[ @"isCheckedOut", @"isLocked", @"isUnavailable" ]) {
		[cell setValue:@YES forKey:key];
		XCTAssertEqualObjects([cell valueForKey:key], @YES);
		[cell setValue:@NO forKey:key];
		XCTAssertEqualObjects([cell valueForKey:key], @NO);
	}
}

@end
