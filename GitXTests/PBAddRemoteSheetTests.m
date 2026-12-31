//
//  PBAddRemoteSheetTests.m
//  GitXTests
//
//  Characterization tests for PBAddRemoteSheet, written alongside its
//  Objective-C-to-Swift migration.  The sheet presents itself through the
//  window controller's window, which a test cannot drive, so the tests hand
//  the sheet a stub window controller whose -window is nil: the modal steps
//  then message nil and stay off screen, while the validation and error
//  message behaviour runs as it does in the application.
//

#import <XCTest/XCTest.h>

#import "PBAddRemoteSheet.h"
#import "PBGitRepository.h"
#import "PBGitRepositoryDocument.h"
#import "PBGitWindowController.h"

// The sheet reaches its repository through windowController.document.repository,
// and a test has no document, so it supplies the repository through both stubs.
@interface PBAddRemoteSheetTestsDocument : PBGitRepositoryDocument
@property (nonatomic, strong) PBGitRepository *stubRepository;
@end

@implementation PBAddRemoteSheetTestsDocument

- (PBGitRepository *)repository
{
	return self.stubRepository;
}

@end

@interface PBAddRemoteSheetTestsWindowController : PBGitWindowController
@end

@implementation PBAddRemoteSheetTestsWindowController

// The stub never shows a window: -window answers nil, so the sheet's modal
// steps message nil instead of presenting, and the RepositoryWindow nib never
// loads.
- (NSWindow *)window
{
	return nil;
}

@end

@interface RJModalSheetWindowProbe : NSObject
@property (nonatomic, copy) void (^completion)(NSModalResponse);
@property NSModalResponse lastReturnCode;
@end

@implementation RJModalSheetWindowProbe
- (void)beginSheet:(NSWindow *)sheet completionHandler:(void (^)(NSModalResponse))handler
{
	self.completion = handler;
}
- (void)endSheet:(NSWindow *)sheet returnCode:(NSModalResponse)returnCode
{
	self.lastReturnCode = returnCode;
}
@end

@interface RJModalSheetControllerProbe : PBGitWindowController
@property (nonatomic, strong) RJModalSheetWindowProbe *probe;
@end

@implementation RJModalSheetControllerProbe
- (NSWindow *)window
{
	return (NSWindow *)self.probe;
}
@end

@interface RJModalSheetProbe : RJModalRepoSheet
@end

@implementation RJModalSheetProbe
- (NSWindow *)window
{
	return nil;
}
@end

@interface RJModalRepoSheet (ModalSheetTesting)
- (void)presentSheet;
- (void)endSheetWithReturnCode:(NSModalResponse)returnCode;
@end

@interface RJModalSheetDispatchProbe : RJModalSheetProbe
@property NSUInteger presentations;
@property NSModalResponse lastReturnCode;
@end

@implementation RJModalSheetDispatchProbe
- (void)presentSheet
{
	self.presentations++;
}
- (void)endSheetWithReturnCode:(NSModalResponse)returnCode
{
	self.lastReturnCode = returnCode;
}
@end

// -acceptSheet: and -cancelSheet: end the sheet through the window controller's
// window.  The tests record the hand-over instead, so -addRemote: and
// -cancelOperation: can be asserted on without presenting anything.
@interface PBAddRemoteSheetTestsSheet : PBAddRemoteSheet
@property (nonatomic, strong) id acceptedSender;
@property (nonatomic, strong) id cancelledSender;
@end

@implementation PBAddRemoteSheetTestsSheet

- (void)acceptSheet:(id)sender
{
	self.acceptedSender = sender;
}

- (void)cancelSheet:(id)sender
{
	self.cancelledSender = sender;
}

@end

@interface PBAddRemoteSheetTests : XCTestCase
@property (nonatomic, strong) PBAddRemoteSheetTestsWindowController *windowController;
@property (nonatomic, strong) PBAddRemoteSheetTestsDocument *document;
@property (nonatomic, strong) PBGitRepository *repository;
@property (nonatomic, strong) NSURL *repositoryURL;
@end

@implementation PBAddRemoteSheetTests

- (void)setUp
{
	[super setUp];

	// -checkRefFormat: asks libgit2 whether the name is well formed, so the
	// sheet is given a repository that is really open, however little it holds.
	NSURL *repositoryURL = [[NSURL fileURLWithPath:NSTemporaryDirectory()]
							URLByAppendingPathComponent:[NSUUID UUID].UUIDString];
	[[NSFileManager defaultManager] createDirectoryAtURL:repositoryURL withIntermediateDirectories:YES attributes:nil error:NULL];
	self.repositoryURL = repositoryURL;

	NSTask *task = [[NSTask alloc] init];
	task.executableURL = [NSURL fileURLWithPath:@"/usr/bin/git"];
	task.currentDirectoryURL = repositoryURL;
	task.arguments = @[ @"init", @"-q" ];
	task.environment = @{@"PATH" : @"/usr/bin:/bin",
						  @"GIT_CONFIG_GLOBAL" : @"/dev/null",
						  @"GIT_CONFIG_SYSTEM" : @"/dev/null"};

	NSError *error = nil;
	[task launchAndReturnError:&error];
	[task waitUntilExit];
	XCTAssertEqual(task.terminationStatus, 0, @"git init failed, so the fixture is not the one these tests describe");

	self.repository = [[PBGitRepository alloc] initWithURL:repositoryURL error:&error];
	XCTAssertNotNil(self.repository, @"%@", error);

	self.document = [[PBAddRemoteSheetTestsDocument alloc] init];
	self.document.stubRepository = self.repository;

	self.windowController = [[PBAddRemoteSheetTestsWindowController alloc] init];
	self.windowController.document = self.document;
}

- (void)tearDown
{
	self.windowController = nil;
	self.document = nil;
	self.repository = nil;
	[[NSFileManager defaultManager] removeItemAtURL:self.repositoryURL error:NULL];
	self.repositoryURL = nil;
	[super tearDown];
}

- (PBAddRemoteSheetTestsSheet *)sheet
{
	PBAddRemoteSheetTestsSheet *sheet = [[PBAddRemoteSheetTestsSheet alloc] initWithWindowNibName:@"PBAddRemoteSheet"
																				 windowController:self.windowController];
	XCTAssertNotNil(sheet.window);
	return sheet;
}

- (void)testModalSheetIgnoresTemporaryHideAndCompletesAfterShowingAgain
{
	RJModalSheetControllerProbe *controller = [RJModalSheetControllerProbe new];
	controller.probe = [RJModalSheetWindowProbe new];
	RJModalSheetProbe *sheet = [[RJModalSheetProbe alloc] initWithWindowNibName:@"unused" windowController:controller];
	__block NSUInteger completionCount = 0;
	__block id completedSheet = nil;
	__block NSModalResponse completedResponse = 0;
	[sheet beginSheetWithCompletionHandler:^(id finishedSheet, NSModalResponse response) {
		completionCount++;
		completedSheet = finishedSheet;
		completedResponse = response;
	}];
	XCTAssertNotNil(controller.probe.completion);
	[sheet hide];
	XCTAssertEqual(controller.probe.lastReturnCode, NSModalResponseStop);
	controller.probe.completion(NSModalResponseStop);
	XCTAssertEqual(completionCount, 0u);
	[sheet show];
	controller.probe.completion(NSModalResponseOK);
	XCTAssertEqual(completionCount, 1u);
	XCTAssertEqual(completedSheet, sheet);
	XCTAssertEqual(completedResponse, NSModalResponseOK);
	controller.probe.completion = nil;
}

- (void)testModalSheetActionsSendTheExpectedReturnCodes
{
	RJModalSheetControllerProbe *controller = [RJModalSheetControllerProbe new];
	controller.probe = [RJModalSheetWindowProbe new];
	RJModalSheetProbe *sheet = [[RJModalSheetProbe alloc] initWithWindowNibName:@"unused" windowController:controller];
	[sheet acceptSheet:nil];
	XCTAssertEqual(controller.probe.lastReturnCode, NSModalResponseOK);
	[sheet cancelSheet:nil];
	XCTAssertEqual(controller.probe.lastReturnCode, NSModalResponseCancel);
	[sheet dismiss];
	XCTAssertEqual(controller.probe.lastReturnCode, NSModalResponseAbort);
	[sheet cancelOperation:nil];
	XCTAssertEqual(controller.probe.lastReturnCode, NSModalResponseCancel);
}

- (void)testModalSheetRejectsMissingWindowController
{
	XCTAssertThrows([[RJModalSheetProbe alloc] initWithWindowNibName:@"unused" windowController:nil]);
	RJModalSheetControllerProbe *controller = [RJModalSheetControllerProbe new];
	RJModalSheetProbe *sheet = [[RJModalSheetProbe alloc] initWithWindowNibName:@"unused" windowController:controller];
	sheet.windowController = nil;
	XCTAssertThrows([sheet beginSheetWithCompletionHandler:nil]);
	XCTAssertThrows([sheet hide]);
}

- (void)testModalSheetActionsDispatchToSubclassOverrides
{
	RJModalSheetDispatchProbe *sheet = [[RJModalSheetDispatchProbe alloc] initWithWindowNibName:@"unused"];
	[sheet beginSheetWithCompletionHandler:nil];
	[sheet show];
	XCTAssertEqual(sheet.presentations, 2u);
	[sheet hide];
	XCTAssertEqual(sheet.lastReturnCode, NSModalResponseStop);
	[sheet cancelSheet:nil];
	XCTAssertEqual(sheet.lastReturnCode, NSModalResponseCancel);
	[sheet dismiss];
	XCTAssertEqual(sheet.lastReturnCode, NSModalResponseAbort);
}

- (void)testModalSheetCompletionUsesTheCurrentHandler
{
	RJModalSheetControllerProbe *controller = [RJModalSheetControllerProbe new];
	controller.probe = [RJModalSheetWindowProbe new];
	RJModalSheetProbe *sheet = [[RJModalSheetProbe alloc] initWithWindowNibName:@"unused" windowController:controller];
	__block NSUInteger firstCount = 0;
	__block NSUInteger secondCount = 0;
	[sheet beginSheetWithCompletionHandler:^(id finishedSheet, NSModalResponse response) { firstCount++; }];
	void (^firstPresentation)(NSModalResponse) = controller.probe.completion;
	[sheet beginSheetWithCompletionHandler:^(id finishedSheet, NSModalResponse response) { secondCount++; }];
	firstPresentation(NSModalResponseOK);
	XCTAssertEqual(firstCount, 0u);
	XCTAssertEqual(secondCount, 1u);
	[sheet beginSheetWithCompletionHandler:nil];
	XCTAssertNoThrow(firstPresentation(NSModalResponseOK));
	controller.probe.completion = nil;
}

// The xib names the sheet as its File's Owner and connects its outlets, so the
// migrated class must answer to the nib's connections.
- (void)testTheNibLoadsTheSheetWithItsOutletsConnected
{
	PBAddRemoteSheet *sheet = [[PBAddRemoteSheet alloc] initWithWindowNibName:@"PBAddRemoteSheet"];

	XCTAssertNotNil(sheet);
	XCTAssertNotNil(sheet.window);
	XCTAssertNotNil(sheet.remoteName);
	XCTAssertNotNil(sheet.remoteURL);
	XCTAssertNotNil(sheet.errorMessage);
	XCTAssertNotNil(sheet.browseAccessoryView);
}

// The xib drives the sheet through these actions, and PBGitWindowController
// opens it through the class method.
- (void)testTheSheetAnswersTheSelectorsTheXibAndCallersUse
{
	XCTAssertTrue([PBAddRemoteSheet respondsToSelector:@selector(beginSheetWithWindowController:completionHandler:)]);
	XCTAssertTrue([PBAddRemoteSheet instancesRespondToSelector:@selector(browseFolders:)]);
	XCTAssertTrue([PBAddRemoteSheet instancesRespondToSelector:@selector(addRemote:)]);
	XCTAssertTrue([PBAddRemoteSheet instancesRespondToSelector:@selector(showHideHiddenFiles:)]);
	XCTAssertTrue([PBAddRemoteSheet instancesRespondToSelector:@selector(cancelOperation:)]);
	XCTAssertTrue([PBAddRemoteSheet instancesRespondToSelector:@selector(acceptSheet:)]);
	XCTAssertTrue([PBAddRemoteSheet instancesRespondToSelector:@selector(cancelSheet:)]);
}

// -beginSheetWithCompletionHandler: clears the error message before the sheet
// shows, so a message from an earlier attempt does not linger.  The stub
// window controller's window is nil, so presenting does nothing here.
- (void)testBeginningTheSheetClearsTheErrorMessage
{
	PBAddRemoteSheetTestsSheet *sheet = [self sheet];
	sheet.errorMessage.stringValue = @"stale message";

	[sheet beginSheetWithCompletionHandler:nil];

	XCTAssertEqualObjects(sheet.errorMessage.stringValue, @"", @"the old message is gone before the sheet shows");
}

- (void)testAddRemoteWithoutANameReportsTheMissingName
{
	PBAddRemoteSheetTestsSheet *sheet = [self sheet];
	sheet.errorMessage.stringValue = @"stale message";
	sheet.remoteName.stringValue = @"";
	sheet.remoteURL.stringValue = @"https://example.com/repo.git";

	[sheet addRemote:@"add-remote-button"];

	XCTAssertEqualObjects(sheet.errorMessage.stringValue, @"Remote name is required");
	XCTAssertNil(sheet.acceptedSender, @"the sheet is not accepted");
}

- (void)testAddRemoteWithAnInvalidNameReportsTheInvalidName
{
	PBAddRemoteSheetTestsSheet *sheet = [self sheet];
	sheet.remoteName.stringValue = @"bad..name";
	sheet.remoteURL.stringValue = @"https://example.com/repo.git";

	[sheet addRemote:@"add-remote-button"];

	XCTAssertEqualObjects(sheet.errorMessage.stringValue, @"Invalid remote name");
	XCTAssertNil(sheet.acceptedSender, @"the sheet is not accepted");
}

- (void)testAddRemoteWithoutAURLReportsTheMissingURL
{
	PBAddRemoteSheetTestsSheet *sheet = [self sheet];
	sheet.remoteName.stringValue = @"origin";
	sheet.remoteURL.stringValue = @"";

	[sheet addRemote:@"add-remote-button"];

	XCTAssertEqualObjects(sheet.errorMessage.stringValue, @"Remote URL is required");
	XCTAssertNil(sheet.acceptedSender, @"the sheet is not accepted");
}

// Both fields empty: the name is checked first, so its message is the one shown.
- (void)testAddRemoteChecksTheNameBeforeTheURL
{
	PBAddRemoteSheetTestsSheet *sheet = [self sheet];
	sheet.remoteName.stringValue = @"";
	sheet.remoteURL.stringValue = @"";

	[sheet addRemote:@"add-remote-button"];

	XCTAssertEqualObjects(sheet.errorMessage.stringValue, @"Remote name is required");
}

- (void)testAddRemoteWithValidInputAcceptsTheSheet
{
	PBAddRemoteSheetTestsSheet *sheet = [self sheet];
	sheet.errorMessage.stringValue = @"stale message";
	sheet.remoteName.stringValue = @"origin";
	sheet.remoteURL.stringValue = @"https://example.com/repo.git";

	id sender = @"add-remote-button";
	[sheet addRemote:sender];

	XCTAssertEqualObjects(sheet.acceptedSender, sender, @"the sheet hands the sender to -acceptSheet:");
	XCTAssertEqualObjects(sheet.errorMessage.stringValue, @"", @"no error stands in the way");
}

// The xib's Cancel button and Cmd-. both route through -cancelOperation:,
// which hands over to -cancelSheet:.
- (void)testCancelOperationCancelsTheSheet
{
	PBAddRemoteSheetTestsSheet *sheet = [self sheet];

	id sender = @"cancel-button";
	[sheet cancelOperation:sender];

	XCTAssertEqualObjects(sheet.cancelledSender, sender, @"the sheet hands the sender to -cancelSheet:");
	XCTAssertNil(sheet.acceptedSender);
}

- (void)testShowHideHiddenFilesFollowsTheCheckBoxOnTheBrowseSheet
{
	PBAddRemoteSheetTestsSheet *sheet = [self sheet];
	NSOpenPanel *panel = [[NSOpenPanel alloc] init];
	sheet.browseSheet = panel;

	NSButton *checkBox = [[NSButton alloc] init];

	checkBox.state = NSControlStateValueOn;
	[sheet showHideHiddenFiles:checkBox];
	XCTAssertTrue(panel.showsHiddenFiles);

	checkBox.state = NSControlStateValueOff;
	[sheet showHideHiddenFiles:checkBox];
	XCTAssertFalse(panel.showsHiddenFiles);
}

@end