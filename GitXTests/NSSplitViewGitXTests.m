//
//  NSSplitViewGitXTests.m
//  GitXTests
//

#import <XCTest/XCTest.h>

#import "NSSplitView+GitX.h"

@interface NSSplitViewGitXTests : XCTestCase
@property (nonatomic, copy) NSString *defaultsKey;
@end

@implementation NSSplitViewGitXTests

- (NSSplitView *)splitViewVertical:(BOOL)vertical savedFrames:(NSArray<NSString *> *)savedFrames
{
	NSString *autosaveName = [NSString stringWithFormat:@"GitXTest-%@", [NSUUID UUID].UUIDString];
	NSSplitView *splitView = [[NSSplitView alloc] initWithFrame:NSMakeRect(0, 0, 200, 100)];
	splitView.autosaveName = autosaveName;
	splitView.vertical = vertical;

	for (NSInteger index = 0; index < 2; index++) {
		NSView *subview = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 80, 30)];
		[splitView addSubview:subview];
	}

	self.defaultsKey = [NSString stringWithFormat:@"NSSplitView Subview Frames %@", autosaveName];
	if (savedFrames)
		[[NSUserDefaults standardUserDefaults] setObject:savedFrames forKey:self.defaultsKey];

	return splitView;
}

- (void)tearDown
{
	if (self.defaultsKey)
		[[NSUserDefaults standardUserDefaults] removeObjectForKey:self.defaultsKey];

	[super tearDown];
}

- (void)testMissingSavedFramesLeaveSubviewFramesUnchanged
{
	NSSplitView *splitView = [self splitViewVertical:NO savedFrames:nil];
	NSView *subview = splitView.subviews[0];
	NSRect originalFrame = subview.frame;

	[splitView pb_restoreAutosavedPositions];

	XCTAssertTrue(NSEqualRects(subview.frame, originalFrame));
}

- (void)testHorizontalSplitRestoresHeightAndHiddenState
{
	NSSplitView *splitView = [self splitViewVertical:NO savedFrames:@[@"0, 0, 80, 45, 1"]];
	NSView *subview = splitView.subviews[0];

	[splitView pb_restoreAutosavedPositions];

	XCTAssertEqualWithAccuracy(subview.frame.size.height, 45, 0.001);
	XCTAssertTrue(subview.isHidden);
}

- (void)testVerticalSplitRestoresWidthWithoutChangingHeight
{
	NSSplitView *splitView = [self splitViewVertical:YES savedFrames:@[@"0, 0, 65, 30, 0"]];
	NSView *subview = splitView.subviews[0];

	[splitView pb_restoreAutosavedPositions];

	XCTAssertEqualWithAccuracy(subview.frame.size.width, 65, 0.001);
	XCTAssertEqualWithAccuracy(subview.frame.size.height, 30, 0.001);
	XCTAssertFalse(subview.isHidden);
}

- (void)testExtraSavedFramesAreIgnoredWhenThereAreFewerSubviews
{
	NSSplitView *splitView = [self splitViewVertical:YES
										 savedFrames:@[@"0, 0, 60, 30, 0",
													   @"0, 0, 70, 30, 1",
													   @"0, 0, 80, 30, 0"]];

	XCTAssertNoThrow([splitView pb_restoreAutosavedPositions]);
	XCTAssertEqualWithAccuracy(splitView.subviews[1].frame.size.width, 70, 0.001);
}

@end
