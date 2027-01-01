//
//  PBQLTextViewTests.m
//  GitXTests
//

#import <XCTest/XCTest.h>

#import "PBQLTextView.h"
#import "PBGitHistoryController.h"

@interface PBTrackingHistoryController : PBGitHistoryController
@property (nonatomic) NSUInteger quickLookToggleCount;
@end

@implementation PBTrackingHistoryController

- (IBAction)toggleQLPreviewPanel:(id)sender
{
	self.quickLookToggleCount++;
}

@end

@interface PBQLTextViewTests : XCTestCase
@end

@implementation PBQLTextViewTests

- (void)testSpaceTogglesQuickLookInsteadOfGoingToTheTextView
{
	PBQLTextView *textView = [[PBQLTextView alloc] initWithFrame:NSZeroRect];
	PBTrackingHistoryController *controller = [[PBTrackingHistoryController alloc] initWithNibName:nil bundle:nil];
	[textView setValue:controller forKey:@"controller"];
	NSEvent *event = [NSEvent keyEventWithType:NSEventTypeKeyDown
									 location:NSZeroPoint
								modifierFlags:0
									timestamp:0
								 windowNumber:0
									  context:nil
								   characters:@" "
				  charactersIgnoringModifiers:@" "
									isARepeat:NO
									  keyCode:49];

	[textView keyDown:event];

	XCTAssertEqual(controller.quickLookToggleCount, 1u);
}

@end
