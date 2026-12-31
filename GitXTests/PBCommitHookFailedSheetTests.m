#import <XCTest/XCTest.h>

#import "PBCommitHookFailedSheet.h"
#import "PBGitRepository.h"
#import "PBGitWindowController.h"

@interface PBCommitHookFailedSheet (Testing)
- (instancetype)initWithWindowNibName:(NSString *)windowNibName andController:(PBGitCommitController *)controller;
@end

static id PBRecordedHookSheet;
static NSString *PBRecordedHookMessage;
static NSString *PBRecordedHookInfo;
static RJSheetCompletionHandler PBRecordedHookHandler;

@interface PBHookSheetForTesting : PBCommitHookFailedSheet
@property (nonatomic, strong) id acceptedSender;
@property (nonatomic, strong) id cancelledSender;
@end

@implementation PBHookSheetForTesting
- (void)acceptSheet:(id)sender
{
	self.acceptedSender = sender;
}
- (void)cancelSheet:(id)sender
{
	self.cancelledSender = sender;
}
- (void)beginMessageSheetWithMessageText:(NSString *)message infoText:(NSString *)info completionHandler:(RJSheetCompletionHandler)handler
{
	PBRecordedHookSheet = self;
	PBRecordedHookMessage = message;
	PBRecordedHookInfo = info;
	PBRecordedHookHandler = handler;
}
@end

@interface PBHookSheetPresentationProbe : PBCommitHookFailedSheet
@property BOOL beganPresentation;
@end

@implementation PBHookSheetPresentationProbe
- (void)beginSheetWithCompletionHandler:(RJSheetCompletionHandler)handler
{
	self.beganPresentation = YES;
}
@end

@interface PBCommitHookFailedSheetTests : XCTestCase
@end

@implementation PBCommitHookFailedSheetTests

- (void)tearDown
{
	PBRecordedHookSheet = nil;
	PBRecordedHookMessage = nil;
	PBRecordedHookInfo = nil;
	PBRecordedHookHandler = nil;
	[super tearDown];
}

- (PBGitCommitController *)commitControllerWithWindowController:(PBGitWindowController *)windowController
{
	return [[PBGitCommitController alloc] initWithRepository:[PBGitRepository new] superController:windowController];
}

- (void)testFactoryPreservesSubclassAndPassesArgumentsAndController
{
	PBGitWindowController *windowController = [PBGitWindowController new];
	PBGitCommitController *controller = [self commitControllerWithWindowController:windowController];
	__block id returnedSheet = nil;
	__block NSModalResponse returnedCode = NSModalResponseAbort;
	RJSheetCompletionHandler handler = ^(id sheet, NSModalResponse code) {
		returnedSheet = sheet;
		returnedCode = code;
	};

	[PBHookSheetForTesting beginWithMessageText:@"Hook failed" infoText:@"Details" commitController:controller completionHandler:handler];

	XCTAssertTrue([PBRecordedHookSheet isMemberOfClass:PBHookSheetForTesting.class]);
	PBHookSheetForTesting *sheet = PBRecordedHookSheet;
	XCTAssertEqualObjects(sheet.windowNibName, @"PBCommitHookFailedSheet");
	XCTAssertEqual(sheet.windowController, windowController);
	XCTAssertEqual(sheet.commitController, controller);
	XCTAssertEqualObjects(PBRecordedHookMessage, @"Hook failed");
	XCTAssertEqualObjects(PBRecordedHookInfo, @"Details");
	XCTAssertNotNil(PBRecordedHookHandler);
	PBRecordedHookHandler(sheet, NSModalResponseOK);
	XCTAssertEqual(returnedSheet, sheet);
	XCTAssertEqual(returnedCode, NSModalResponseOK);
}

- (void)testActionsForwardTheSenderToAcceptAndCancel
{
	PBGitWindowController *windowController = [PBGitWindowController new];
	PBGitCommitController *controller = [self commitControllerWithWindowController:windowController];
	PBHookSheetForTesting *sheet = [[PBHookSheetForTesting alloc] initWithWindowNibName:@"PBCommitHookFailedSheet" andController:controller];
	id sender = [NSObject new];

	[sheet forceCommit:sender];
	[sheet closeMessageSheet:sender];
	XCTAssertEqual(sheet.acceptedSender, sender);
	XCTAssertEqual(sheet.cancelledSender, sender);
}

- (void)testNibConnectsOutletsAndActions
{
	PBCommitHookFailedSheet *sheet = [[PBCommitHookFailedSheet alloc] initWithWindowNibName:@"PBCommitHookFailedSheet"];
	XCTAssertNotNil(sheet.window);
	XCTAssertNotNil(sheet.iconView);
	XCTAssertNotNil(sheet.messageField);
	XCTAssertNotNil(sheet.infoView);
	XCTAssertNotNil(sheet.scrollView);

	NSMutableSet<NSString *> *actions = [NSMutableSet set];
	for (NSView *view in sheet.window.contentView.subviews) {
		if ([view isKindOfClass:NSButton.class]) {
			NSButton *button = (NSButton *)view;
			if (button.target == sheet && button.action)
				[actions addObject:NSStringFromSelector(button.action)];
		}
	}
	NSSet *expected = [NSSet setWithArray:@[ @"forceCommit:", @"closeMessageSheet:" ]];
	XCTAssertEqualObjects(actions, expected);
}

- (void)testMessageAndInfoAreLoadedBeforePresentation
{
	PBHookSheetPresentationProbe *sheet = [[PBHookSheetPresentationProbe alloc] initWithWindowNibName:@"PBCommitHookFailedSheet"];
	[sheet beginMessageSheetWithMessageText:@"Hook failed" infoText:@"Details" completionHandler:nil];

	XCTAssertTrue(sheet.beganPresentation);
	XCTAssertEqualObjects(sheet.messageField.stringValue, @"Hook failed");
	XCTAssertEqualObjects(sheet.infoView.string, @"Details");
}

@end
