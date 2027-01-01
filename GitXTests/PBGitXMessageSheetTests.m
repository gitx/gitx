#import <XCTest/XCTest.h>

#import "PBGitXMessageSheet.h"
#import "PBGitWindowController.h"

static id recordedSheet;
static NSString *recordedMessage;
static NSString *recordedInfo;
static RJSheetCompletionHandler recordedHandler;

@interface PBMessageSheetFactoryProbe : PBGitXMessageSheet
@end

@implementation PBMessageSheetFactoryProbe
- (void)beginMessageSheetWithMessageText:(NSString *)message infoText:(NSString *)info completionHandler:(RJSheetCompletionHandler)handler
{
	recordedSheet = self;
	recordedMessage = message;
	recordedInfo = info;
	recordedHandler = handler;
}
@end

@interface PBMessageSheetPresentationProbe : PBGitXMessageSheet
@property BOOL beganPresentation;
@end

@implementation PBMessageSheetPresentationProbe
- (void)beginSheetWithCompletionHandler:(RJSheetCompletionHandler)handler
{
	self.beganPresentation = YES;
}
@end

@interface PBGitXMessageSheetTests : XCTestCase
@end

@implementation PBGitXMessageSheetTests

- (void)tearDown
{
	recordedSheet = nil;
	recordedMessage = nil;
	recordedInfo = nil;
	recordedHandler = nil;
	[super tearDown];
}

- (void)testFactoryPreservesSubclassAndCompletionHandler
{
	PBGitWindowController *controller = [PBGitWindowController new];
	RJSheetCompletionHandler handler = ^(id sheet, NSModalResponse response) {};
	[PBMessageSheetFactoryProbe beginSheetWithMessage:@"Title" info:@"Details" windowController:controller completionHandler:handler];

	XCTAssertTrue([recordedSheet isMemberOfClass:PBMessageSheetFactoryProbe.class]);
	XCTAssertEqual([recordedSheet windowController], controller);
	XCTAssertEqualObjects(recordedMessage, @"Title");
	XCTAssertEqualObjects(recordedInfo, @"Details");
	XCTAssertNotNil(recordedHandler);
}

- (void)testErrorFactoryPreservesFailureAndRecoveryText
{
	NSError *error = [NSError errorWithDomain:@"test" code:1 userInfo:@{
		NSLocalizedDescriptionKey: @"Failure",
		NSLocalizedFailureReasonErrorKey: @"Reason",
		NSLocalizedRecoverySuggestionErrorKey: @"Try again",
	}];
	[PBMessageSheetFactoryProbe beginSheetWithError:error windowController:[PBGitWindowController new]];
	XCTAssertEqualObjects(recordedMessage, @"Failure");
	NSString *recoveryHeader = NSLocalizedString(@"Maybe you could try the following:", @"PBGitXMessageSheet - localized recovery suggestion header");
	XCTAssertEqualObjects(recordedInfo, ([NSString stringWithFormat:@"Reason\n\n%@", recoveryHeader]));
}

- (void)testNibConnectsOutletsAndLoadsTextBeforePresentation
{
	PBMessageSheetPresentationProbe *sheet = [[PBMessageSheetPresentationProbe alloc] initWithWindowNibName:@"PBGitXMessageSheet"];
	[sheet beginMessageSheetWithMessageText:@"Title" infoText:@"Details" completionHandler:nil];

	XCTAssertTrue(sheet.beganPresentation);
	XCTAssertNotNil(sheet.iconView);
	XCTAssertNotNil(sheet.scrollView);
	XCTAssertEqualObjects(sheet.messageField.stringValue, @"Title");
	XCTAssertEqualObjects(sheet.infoView.string, @"Details");
}

- (void)testOutletRetainsItsAssignedView
{
	PBGitXMessageSheet *sheet = [[PBGitXMessageSheet alloc] initWithWindowNibName:@"PBGitXMessageSheet"];
	__weak NSImageView *weakView;
	@autoreleasepool {
		NSImageView *view = [NSImageView new];
		weakView = view;
		sheet.iconView = view;
	}
	XCTAssertNotNil(weakView);
	XCTAssertEqual(sheet.iconView, weakView);
}

- (void)testNilTextStillRaisesAnObjectiveCException
{
	PBMessageSheetPresentationProbe *sheet = [[PBMessageSheetPresentationProbe alloc] initWithWindowNibName:@"PBGitXMessageSheet"];
	XCTAssertThrows([sheet beginMessageSheetWithMessageText:nil infoText:@"Details" completionHandler:nil]);
	XCTAssertThrows([sheet beginMessageSheetWithMessageText:@"Title" infoText:nil completionHandler:nil]);
}

- (void)testTextPreservesUnpairedUTF16
{
	unichar surrogate = 0xD800;
	NSString *text = [NSString stringWithCharacters:&surrogate length:1];
	PBMessageSheetPresentationProbe *sheet = [[PBMessageSheetPresentationProbe alloc] initWithWindowNibName:@"PBGitXMessageSheet"];
	[sheet beginMessageSheetWithMessageText:text infoText:text completionHandler:nil];
	XCTAssertEqual([sheet.messageField.stringValue characterAtIndex:0], surrogate);
	XCTAssertEqual([sheet.infoView.string characterAtIndex:0], surrogate);
}

@end
