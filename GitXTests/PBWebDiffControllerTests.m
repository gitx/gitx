#import <XCTest/XCTest.h>
#import "PBWebDiffController.h"
#import "PBDiffWindowController.h"

@interface PBWebDiffController (Testing)
- (void)didLoad;
@end

@interface PBWebDiffTestScript : NSObject
@property (nonatomic, copy) NSString *method;
@property (nonatomic, copy) NSArray *arguments;
@end
@implementation PBWebDiffTestScript
- (id)callWebScriptMethod:(NSString *)method withArguments:(NSArray *)arguments
{
	self.method = method;
	self.arguments = arguments;
	return nil;
}
@end

@interface PBWebDiffTestView : NSObject
@property (nonatomic, strong) PBWebDiffTestScript *testScript;
@end
@implementation PBWebDiffTestView
- (WebScriptObject *)windowScriptObject
{
	return (WebScriptObject *)self.testScript;
}
@end

@interface PBWebDiffTestController : PBWebDiffController
- (void)setTestFinishedLoading:(BOOL)finished;
@end
@implementation PBWebDiffTestController
- (void)setTestFinishedLoading:(BOOL)finished
{
	finishedLoading = finished;
}
@end

@interface PBWebDiffTestWindowController : NSWindowController
@property (nonatomic, copy) NSString *diff;
@property (nonatomic) NSUInteger diffReads;
@end
@implementation PBWebDiffTestWindowController
- (NSString *)diff
{
	self.diffReads++;
	return _diff;
}
@end

@interface PBWebDiffControllerTests : XCTestCase
@end
@implementation PBWebDiffControllerTests

- (void)testShowsOnlyLoadedNonNilDiffs
{
	PBWebDiffTestController *controller = [[PBWebDiffTestController alloc] init];
	PBWebDiffTestView *view = [[PBWebDiffTestView alloc] init];
	PBWebDiffTestScript *script = [[PBWebDiffTestScript alloc] init];
	view.testScript = script;
	controller.view = (WebView *)view;

	[controller showDiff:@"not loaded"];
	XCTAssertNil(script.method);
	[controller setTestFinishedLoading:YES];
	[controller showDiff:nil];
	XCTAssertNil(script.method);
	[controller showDiff:@""];
	XCTAssertEqualObjects(script.method, @"setMessage");
	XCTAssertEqualObjects(script.arguments, (@[ @"There are no differences" ]));
	[controller showDiff:@"diff --git a b"];
	XCTAssertEqualObjects(script.method, @"showDiff");
	XCTAssertEqualObjects(script.arguments, (@[ @"diff --git a b" ]));
}

- (void)testDidLoadShowsTheCurrentDiff
{
	PBWebDiffTestController *controller = [[PBWebDiffTestController alloc] init];
	PBWebDiffTestView *view = [[PBWebDiffTestView alloc] init];
	PBWebDiffTestScript *script = [[PBWebDiffTestScript alloc] init];
	view.testScript = script;
	controller.view = (WebView *)view;
	[controller setTestFinishedLoading:YES];
	PBWebDiffTestWindowController *diffController = [[PBWebDiffTestWindowController alloc] init];
	diffController.diff = @"current diff";
	[controller setValue:diffController forKey:@"diffController"];

	[controller didLoad];

	XCTAssertEqualObjects(script.method, @"showDiff");
	XCTAssertEqualObjects(script.arguments, (@[ @"current diff" ]));
}

- (void)testNibConnectsTheControllerAndWebView
{
	PBWebDiffTestWindowController *owner = [[PBWebDiffTestWindowController alloc] init];
	owner.diff = @"example";
	NSNib *nib = [[NSNib alloc] initWithNibNamed:@"PBDiffWindow" bundle:nil];
	NSArray *objects = nil;
	XCTAssertTrue([nib instantiateWithOwner:owner topLevelObjects:&objects]);
	PBWebDiffController *controller = nil;
	for (id object in objects)
		if ([object isKindOfClass:PBWebDiffController.class])
			controller = object;
	XCTAssertNotNil(controller);
	XCTAssertEqual([controller valueForKey:@"diffController"], owner);
	XCTAssertNotNil(controller.view);
	XCTAssertEqualObjects(controller.startFile, @"diff");
	owner.diffReads = 0;
	owner.diff = @"changed";
	XCTAssertGreaterThan(owner.diffReads, 0u);
	[controller closeView];
	[owner.window close];
}

@end
