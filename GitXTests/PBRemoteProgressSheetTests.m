#import <XCTest/XCTest.h>

#import "PBRemoteProgressSheet.h"
#import "PBGitWindowController.h"

@interface PBProgressSheetProbe : PBRemoteProgressSheet
@property (nonatomic, copy) RJSheetCompletionHandler testCompletion;
@property (nonatomic, strong) id acceptedSender;
@property BOOL acceptedOnMainThread;
@end

@implementation PBProgressSheetProbe
- (void)beginSheetWithCompletionHandler:(RJSheetCompletionHandler)handler
{
	self.testCompletion = handler;
}
- (void)acceptSheet:(id)sender
{
	self.acceptedSender = sender;
	self.acceptedOnMainThread = NSThread.isMainThread;
	self.testCompletion(self, NSModalResponseOK);
}
@end

@interface PBRemoteProgressSheetTests : XCTestCase
@end

@implementation PBRemoteProgressSheetTests

- (void)testFactoriesPreserveSubclassArgumentsAndController
{
	PBGitWindowController *controller = [PBGitWindowController new];
	NSMutableString *title = [NSMutableString stringWithString:@"Title"];
	NSMutableString *description = [NSMutableString stringWithString:@"Working"];
	PBProgressSheetProbe *sheet = [PBProgressSheetProbe progressSheetWithTitle:title description:description windowController:controller];

	XCTAssertTrue([sheet isMemberOfClass:PBProgressSheetProbe.class]);
	XCTAssertEqualObjects(sheet.windowNibName, @"PBRemoteProgressSheet");
	XCTAssertEqual(sheet.windowController, controller);
	XCTAssertEqual([sheet valueForKey:@"title"], title);
	XCTAssertEqual([sheet valueForKey:@"progressDescription"], description);

	PBProgressSheetProbe *withoutController = [PBProgressSheetProbe progressSheetWithTitle:@"Title" description:@"Working"];
	XCTAssertTrue([withoutController isMemberOfClass:PBProgressSheetProbe.class]);
	XCTAssertNil(withoutController.windowController);
}

- (void)testNibLoadsDescriptionAndIndicator
{
	PBProgressSheetProbe *sheet = [PBProgressSheetProbe progressSheetWithTitle:@"Title" description:@"Working"];
	XCTAssertNotNil(sheet.window);
	NSTextField *description = [sheet valueForKey:@"descriptionField"];
	NSProgressIndicator *indicator = [sheet valueForKey:@"progressIndicator"];
	XCTAssertNotNil(description);
	XCTAssertNotNil(indicator);
	XCTAssertEqualObjects(description.stringValue, @"Working");
}

- (void)testLongDescriptionExpandsWindow
{
	PBProgressSheetProbe *sheet = [PBProgressSheetProbe progressSheetWithTitle:@"Title" description:@"Short"];
	NSWindow *window = sheet.window;
	CGFloat originalHeight = window.frame.size.height;
	NSString *longText = [@"A very long progress description " stringByPaddingToLength:1000 withString:@"with more details " startingAtIndex:0];
	[sheet setValue:longText forKey:@"progressDescription"];
	[sheet awakeFromNib];
	XCTAssertGreaterThan(window.frame.size.height, originalHeight);
}

- (void)testNilDescriptionRaisesAnAppKitException
{
	PBProgressSheetProbe *sheet = [[PBProgressSheetProbe alloc] initWithWindowNibName:@"PBRemoteProgressSheet"];
	XCTAssertThrowsSpecificNamed(sheet.window, NSException, NSInternalInconsistencyException);
}

- (void)testExecutionRunsOffMainAndCompletesOnMainWithItsError
{
	PBProgressSheetProbe *sheet = [PBProgressSheetProbe progressSheetWithTitle:@"Title" description:@"Working"];
	XCTestExpectation *completed = [self expectationWithDescription:@"progress completed"];
	NSError *error = [NSError errorWithDomain:@"ProgressTest" code:42 userInfo:nil];
	__block BOOL ranOffMain = NO;

	[sheet
		beginProgressSheetForBlock:^NSError * {
			ranOffMain = !NSThread.isMainThread;
			return error;
		}
		completionHandler:^(NSError *result) {
			XCTAssertTrue(NSThread.isMainThread);
			XCTAssertEqual(result, error);
			[completed fulfill];
		}];
	[self waitForExpectations:@[ completed ] timeout:5];
	XCTAssertTrue(ranOffMain);
	XCTAssertTrue(sheet.acceptedOnMainThread);
	XCTAssertEqual(sheet.acceptedSender, sheet);
}

- (void)testSuccessfulExecutionCompletesWithoutError
{
	PBProgressSheetProbe *sheet = [PBProgressSheetProbe progressSheetWithTitle:@"Title" description:@"Working"];
	XCTestExpectation *completed = [self expectationWithDescription:@"progress completed"];
	[sheet
		beginProgressSheetForBlock:^NSError * {
			return nil;
		}
		completionHandler:^(NSError *result) {
			XCTAssertNil(result);
			[completed fulfill];
		}];
	[self waitForExpectations:@[ completed ] timeout:5];
}

@end
