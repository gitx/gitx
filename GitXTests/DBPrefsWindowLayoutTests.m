#import <XCTest/XCTest.h>

#import "DBPrefsWindowController.h"

@interface DBPrefsWindowLayoutTests : XCTestCase
@end

@implementation DBPrefsWindowLayoutTests

- (void)testWindowFrameFitsEachPaneWithoutMovingItsTopEdge
{
	DBPrefsWindowController *controller = [[DBPrefsWindowController alloc] initWithWindow:nil];
	NSWindow *window = [[NSWindow alloc] initWithContentRect:NSMakeRect(70, 120, 650, 400)
												 styleMask:NSWindowStyleMaskTitled
												   backing:NSBackingStoreBuffered
													 defer:NO];
	controller.window = window;
	NSRect original = window.frame;
	CGFloat decorationHeight = NSHeight(original) - NSHeight([window contentRectForFrameRect:original]);

	for (NSNumber *width in @[ @200, @560, @800 ]) {
		NSView *view = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, width.doubleValue, 235)];
		NSRect result = [controller frameForView:view];

		XCTAssertEqualWithAccuracy(NSMinX(result), NSMinX(original), 0.001);
		XCTAssertEqualWithAccuracy(NSWidth(result), MAX(width.doubleValue, 560), 0.001);
		XCTAssertEqualWithAccuracy(NSHeight(result), 235 + decorationHeight, 0.001);
		XCTAssertEqualWithAccuracy(NSMaxY(result), NSMaxY(original), 0.001);
	}
}

@end
