//
//  GLFileViewLayoutTests.m
//  GitXTests
//

#import <XCTest/XCTest.h>
#import "GLFileView.h"

@interface GLFileView (SplitLayoutTests)
- (void)splitView:(NSSplitView *)splitView resizeSubviewsWithOldSize:(NSSize)oldSize;
@end

// The type bar is an outlet, so a test has to hand it over itself. Only the
// room it takes up matters here, which any view can stand in for.
@interface PBLayoutStubFileView : GLFileView
- (void)useTypeBar:(id)bar;
@end

@implementation PBLayoutStubFileView

- (void)useTypeBar:(id)bar
{
	typeBar = bar;
}

@end

@interface PBSplitLayoutRecordingView : NSView
@property NSRect assignedFrame;
@end
@implementation PBSplitLayoutRecordingView
- (void)setFrame:(NSRect)frame
{
	self.assignedFrame = frame;
	[super setFrame:frame];
}
@end

@interface GLFileViewLayoutTests : XCTestCase
@property (nonatomic, strong) NSView *container;
@property (nonatomic, strong) NSView *typeBar;
@property (nonatomic, strong) PBLayoutStubFileView *fileView;
@end

@implementation GLFileViewLayoutTests

- (void)buildViewerOfHeight:(CGFloat)height barHeight:(CGFloat)barHeight
{
	self.container = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 400, height)];
	self.typeBar = [[NSView alloc] initWithFrame:NSMakeRect(0, height - barHeight, 400, barHeight)];
	[self.container addSubview:self.typeBar];

	self.fileView = [[PBLayoutStubFileView alloc] init];
	[self.fileView useTypeBar:self.typeBar];
}

- (void)testTheViewerStopsWhereTheTypeBarStarts
{
	[self buildViewerOfHeight:214 barHeight:25];

	NSRect frame = [self.fileView frameForWebView];

	XCTAssertEqual(NSMaxY(frame), 189.0, @"the file has to end below the bar, not behind it");
	XCTAssertEqual(NSMinY(frame), 0.0);
	XCTAssertEqual(NSWidth(frame), 400.0, @"the whole width is still the viewer's to use");
}

- (void)testTheViewerFollowsTheContainerItSitsIn
{
	[self buildViewerOfHeight:900 barHeight:25];

	XCTAssertEqual(NSMaxY([self.fileView frameForWebView]), 875.0, @"a resized window leaves the bar where it is");
}

- (void)testATallerTypeBarTakesItsOwnRoom
{
	[self buildViewerOfHeight:214 barHeight:46];

	XCTAssertEqual(NSMaxY([self.fileView frameForWebView]), 168.0);
}

- (NSSplitView *)splitViewWithWidth:(CGFloat)width leftWidth:(CGFloat)leftWidth
{
	NSSplitView *split = [[NSSplitView alloc] initWithFrame:NSMakeRect(0, 0, width, 80)];
	split.vertical = YES;
	[split addSubview:[[NSView alloc] initWithFrame:NSMakeRect(0, 0, leftWidth, 20)]];
	[split addSubview:[[NSView alloc] initWithFrame:NSMakeRect(0, 0, 20, 20)]];
	return split;
}

- (void)testSplitResizeKeepsTheLeftWidthWhenTheRightSideHasRoom
{
	NSSplitView *split = [self splitViewWithWidth:500 leftWidth:200];
	GLFileView *fileView = [GLFileView new];
	[fileView splitView:split resizeSubviewsWithOldSize:NSZeroSize];
	NSRect left = split.subviews[0].frame;
	NSRect right = split.subviews[1].frame;
	XCTAssertEqualWithAccuracy(left.size.width, 200, 0.001);
	XCTAssertEqualWithAccuracy(left.size.height, 80, 0.001);
	XCTAssertEqualWithAccuracy(right.origin.x, 200 + split.dividerThickness, 0.001);
	XCTAssertEqualWithAccuracy(NSMaxX(right), 500, 0.001);
	XCTAssertEqualWithAccuracy(right.size.height, 80, 0.001);
}

- (void)testSplitResizeShrinksTheLeftSideToKeepTheRightMinimum
{
	NSSplitView *split = [self splitViewWithWidth:300 leftWidth:200];
	GLFileView *fileView = [GLFileView new];
	[fileView splitView:split resizeSubviewsWithOldSize:NSZeroSize];
	NSRect left = split.subviews[0].frame;
	NSRect right = split.subviews[1].frame;
	XCTAssertEqualWithAccuracy(left.size.width, 300 - 180 - split.dividerThickness, 0.001);
	XCTAssertEqualWithAccuracy(right.size.width, 180, 0.001);
	XCTAssertEqualWithAccuracy(NSMaxX(right), 300, 0.001);
}

- (void)testSplitResizePassesThroughTheCalculatedWidthWhenNarrowerThanTheMinimum
{
	NSSplitView *split = [[NSSplitView alloc] initWithFrame:NSMakeRect(0, 0, 100, 80)];
	split.vertical = YES;
	PBSplitLayoutRecordingView *left = [[PBSplitLayoutRecordingView alloc] initWithFrame:NSMakeRect(0, 0, 50, 80)];
	[split addSubview:left];
	[split addSubview:[[NSView alloc] initWithFrame:NSZeroRect]];
	[[GLFileView new] splitView:split resizeSubviewsWithOldSize:NSZeroSize];
	XCTAssertEqualWithAccuracy(left.assignedFrame.size.width, 100 - 180 - split.dividerThickness, 0.001);
}

@end
