#import <XCTest/XCTest.h>
#import <objc/runtime.h>

#import "PBWebChangesController.h"
#import "PBGitDefaults.h"

@interface PBWebController (BehaviorTests)
- (void)didLoad;
- (void)effectiveAppearanceDidChange:(NSNotification *)notification;
- (void)preferencesChanged;
- (void)preferencesChangedWithNotification:(NSNotification *)notification;
- (void)windowWillStartLiveResizeWithNotification:(NSNotification *)notification;
- (void)windowDidEndLiveResizeWithNotification:(NSNotification *)notification;
- (BOOL)isFeatureEnabled:(NSString *)feature;
- (void)webView:(id)view didFinishLoadForFrame:(id)frame;
- (void)webView:(WebView *)view didClearWindowObject:(WebScriptObject *)object forFrame:(WebFrame *)frame;
- (void)webView:(WebView *)view decidePolicyForNavigationAction:(NSDictionary *)action request:(NSURLRequest *)request frame:(WebFrame *)frame decisionListener:(id<WebPolicyDecisionListener>)listener;
@end

@interface PBWebScriptProbe : NSObject
@property (nonatomic, strong) id controller;
@end

@implementation PBWebScriptProbe
- (void)setValue:(id)value forKey:(NSString *)key
{
	if ([key isEqualToString:@"Controller"]) self.controller = value;
	else [super setValue:value forKey:key];
}
@end

@interface PBWebPolicyProbe : NSObject
@property NSUInteger ignored;
@property NSUInteger used;
@end

@implementation PBWebPolicyProbe
- (void)ignore { self.ignored++; }
- (void)use { self.used++; }
@end

@interface PBWebWorkspaceProbe : NSObject
@property (nonatomic, strong) NSURL *openedURL;
@property NSUInteger openCount;
@end

@implementation PBWebWorkspaceProbe
- (BOOL)openURL:(NSURL *)URL
{
	self.openedURL = URL;
	self.openCount++;
	return YES;
}
@end

@interface PBWebRequestProbe : NSObject
@property (nonatomic, strong) NSURL *requestedURL;
@property NSUInteger URLReads;
@end

@implementation PBWebRequestProbe
- (NSURL *)URL
{
	self.URLReads++;
	return self.requestedURL;
}
@end

static PBWebWorkspaceProbe *PBWebTestWorkspace;
static NSWorkspace *PBWebTestSharedWorkspace(id receiver, SEL selector)
{
	return (NSWorkspace *)PBWebTestWorkspace;
}

@interface PBWebControllerProbe : PBWebController
@property NSUInteger loadCount;
@property NSUInteger appearanceCount;
@property NSUInteger preferencesCount;
@property NSUInteger frameRequests;
@property BOOL hideDidLoad;
@end

@implementation PBWebControllerProbe
- (void)didLoad { self.loadCount++; }
- (void)effectiveAppearanceDidChange:(NSNotification *)notification { self.appearanceCount++; }
- (void)preferencesChanged { self.preferencesCount++; }
- (NSRect)frameForWebView
{
	self.frameRequests++;
	return NSMakeRect(3, 5, 70, 90);
}
- (BOOL)respondsToSelector:(SEL)selector
{
	if (self.hideDidLoad && selector == @selector(didLoad)) return NO;
	return [super respondsToSelector:selector];
}
@end

@interface PBWebRecordingView : NSObject
@property NSAutoresizingMaskOptions autoresizingMask;
@property NSRect frame;
@property (nonatomic, strong) PBWebScriptProbe *windowScriptObject;
@end

@implementation PBWebRecordingView
@end

@interface PBWebChangesController (CopyTests)
- (void)copy:(NSString *)text;
@end

static NSPasteboard *PBWebChangesTestPasteboard;

static NSPasteboard *PBWebChangesTestGeneralPasteboard(id receiver, SEL selector)
{
	return PBWebChangesTestPasteboard;
}

@interface PBWebChangesRecordingPasteboard : NSObject
@property (nonatomic, copy) NSString *copiedText;
@end
@implementation PBWebChangesRecordingPasteboard
- (NSInteger)declareTypes:(NSArray *)types owner:(id)owner
{
	return 0;
}
- (BOOL)setString:(NSString *)string forType:(NSPasteboardType)type
{
	self.copiedText = string;
	return YES;
}
@end

@interface PBWebChangesControllerTests : XCTestCase
@end

@implementation PBWebChangesControllerTests

- (void)testWebControllerFinishingLoadDispatchesOnlyWhenSelectorIsAvailable
{
	PBWebControllerProbe *controller = [PBWebControllerProbe new];
	[controller webView:nil didFinishLoadForFrame:nil];
	XCTAssertTrue([[controller valueForKey:@"finishedLoading"] boolValue]);
	XCTAssertEqual(controller.loadCount, 1u);
	XCTAssertEqual(controller.appearanceCount, 1u);
	controller.hideDidLoad = YES;
	[controller webView:nil didFinishLoadForFrame:nil];
	XCTAssertEqual(controller.loadCount, 1u);
	XCTAssertEqual(controller.appearanceCount, 2u);
}

- (void)testWebControllerResizeAndPreferenceNotificationsDispatchDynamically
{
	PBWebControllerProbe *controller = [PBWebControllerProbe new];
	PBWebRecordingView *view = [PBWebRecordingView new];
	controller.view = (WebView *)view;
	[controller preferencesChangedWithNotification:nil];
	XCTAssertEqual(controller.preferencesCount, 1u);
	[controller windowWillStartLiveResizeWithNotification:nil];
	XCTAssertEqual(view.autoresizingMask, NSViewMaxXMargin | NSViewMinYMargin | NSViewMaxYMargin | NSViewHeightSizable);
	[controller windowDidEndLiveResizeWithNotification:nil];
	XCTAssertEqual(view.autoresizingMask, NSViewMinXMargin | NSViewMaxXMargin | NSViewMinYMargin | NSViewMaxYMargin | NSViewWidthSizable | NSViewHeightSizable);
	XCTAssertTrue(NSEqualRects(view.frame, NSMakeRect(3, 5, 70, 90)));
	XCTAssertEqual(controller.frameRequests, 1u);
	controller.view = nil;
	[controller windowDidEndLiveResizeWithNotification:nil];
	XCTAssertEqual(controller.frameRequests, 2u);
}

- (void)testWebControllerFeatureFlagsUsePreferencesAndUnknownFeaturesDefaultToEnabled
{
	PBWebController *controller = [PBWebController new];
	XCTAssertEqual([controller isFeatureEnabled:@"gravatar"], [PBGitDefaults isGravatarEnabled]);
	XCTAssertEqual([controller isFeatureEnabled:@"gist"], [PBGitDefaults isGistEnabled]);
	XCTAssertEqual([controller isFeatureEnabled:@"confirmGist"], [PBGitDefaults confirmPublicGists]);
	XCTAssertEqual([controller isFeatureEnabled:@"publicGist"], [PBGitDefaults isGistPublic]);
	XCTAssertTrue([controller isFeatureEnabled:@"other"]);
	XCTAssertTrue([controller isFeatureEnabled:nil]);
	unichar invalid[] = { 'x', 0xD800 };
	XCTAssertTrue([controller isFeatureEnabled:[NSString stringWithCharacters:invalid length:2]]);
}

- (void)testWebControllerFeatureQueryCanBeCalledOffTheMainThread
{
	PBWebController *controller = [PBWebController new];
	XCTestExpectation *completed = [self expectationWithDescription:@"feature query"];
	dispatch_async(dispatch_get_global_queue(QOS_CLASS_DEFAULT, 0), ^{
		XCTAssertTrue([controller isFeatureEnabled:@"other"]);
		[completed fulfill];
	});
	[self waitForExpectations:@[ completed ] timeout:5];
}

- (void)testWebControllerExposesItselfToTheViewsScriptObject
{
	PBWebController *controller = [PBWebController new];
	PBWebRecordingView *view = [PBWebRecordingView new];
	view.windowScriptObject = [PBWebScriptProbe new];
	controller.view = (WebView *)view;
	[controller webView:nil didClearWindowObject:nil forFrame:nil];
	XCTAssertEqual(view.windowScriptObject.controller, controller);
}

- (void)testWebControllerOpensHTTPExternallyAndKeepsOtherNavigation
{
	PBWebTestWorkspace = [PBWebWorkspaceProbe new];
	Method method = class_getClassMethod(NSWorkspace.class, @selector(sharedWorkspace));
	IMP original = method_setImplementation(method, (IMP)PBWebTestSharedWorkspace);
	@try {
		PBWebController *controller = [PBWebController new];
		PBWebPolicyProbe *listener = [PBWebPolicyProbe new];
		NSURL *URL = [NSURL URLWithString:@"https://example.com/"];
		[controller webView:nil decidePolicyForNavigationAction:nil request:[NSURLRequest requestWithURL:URL] frame:nil decisionListener:(id)listener];
		XCTAssertEqual(listener.ignored, 1u);
		XCTAssertEqual(PBWebTestWorkspace.openedURL, URL);
		[controller webView:nil decidePolicyForNavigationAction:nil request:[NSURLRequest requestWithURL:[NSURL URLWithString:@"gitx://abc/file"]] frame:nil decisionListener:(id)listener];
		XCTAssertEqual(listener.used, 1u);
		XCTAssertEqual(PBWebTestWorkspace.openCount, 1u);
		[controller webView:nil decidePolicyForNavigationAction:nil request:nil frame:nil decisionListener:(id)listener];
		XCTAssertEqual(listener.ignored, 2u);
		XCTAssertEqual(PBWebTestWorkspace.openCount, 2u);
		XCTAssertNil(PBWebTestWorkspace.openedURL);
		PBWebRequestProbe *probe = [PBWebRequestProbe new];
		probe.requestedURL = URL;
		[controller webView:nil decidePolicyForNavigationAction:nil request:(NSURLRequest *)probe frame:nil decisionListener:nil];
		XCTAssertEqual(probe.URLReads, 2u);
		XCTAssertEqual(PBWebTestWorkspace.openedURL, URL);
	} @finally {
		method_setImplementation(method, original);
		PBWebTestWorkspace = nil;
	}
}

- (NSString *)copiedText:(NSString *)text
{
	PBWebChangesTestPasteboard = [NSPasteboard pasteboardWithUniqueName];
	Method method = class_getClassMethod(NSPasteboard.class, @selector(generalPasteboard));
	IMP original = method_setImplementation(method, (IMP)PBWebChangesTestGeneralPasteboard);
	@try {
		[[PBWebChangesController new] copy:text];
		return [PBWebChangesTestPasteboard stringForType:NSPasteboardTypeString];
	} @finally {
		method_setImplementation(method, original);
		[PBWebChangesTestPasteboard releaseGlobally];
		PBWebChangesTestPasteboard = nil;
	}
}

- (void)testCopyRemovesOnePrefixCharacterFromEveryNonemptyLine
{
	XCTAssertEqualObjects([self copiedText:@" line one\n+line two\n\n end\n"], @"line one\nline two\n\nend\n");
	XCTAssertEqualObjects([self copiedText:@""], @"");
	XCTAssertEqualObjects([self copiedText:@"+"], @"");
}

- (void)testCopyPreservesUnicodeAfterThePrefix
{
	XCTAssertEqualObjects([self copiedText:@"+\U0001F680 launch\n+\u00E9"], @"\U0001F680 launch\n\u00E9");
}

- (void)testCopyRemovesOneUTF16CodeUnitRatherThanOneGrapheme
{
	PBWebChangesRecordingPasteboard *pasteboard = [PBWebChangesRecordingPasteboard new];
	PBWebChangesTestPasteboard = (NSPasteboard *)(id)pasteboard;
	Method method = class_getClassMethod(NSPasteboard.class, @selector(generalPasteboard));
	IMP original = method_setImplementation(method, (IMP)PBWebChangesTestGeneralPasteboard);
	@try {
		[[PBWebChangesController new] copy:@"\U0001F680x"];
		XCTAssertEqual(pasteboard.copiedText.length, 2u);
		XCTAssertEqual([pasteboard.copiedText characterAtIndex:0], (unichar)0xDE80);
		XCTAssertEqual([pasteboard.copiedText characterAtIndex:1], (unichar)'x');
		unichar input[] = {'+', 0xDE80, 'x'};
		[[PBWebChangesController new] copy:[NSString stringWithCharacters:input length:3]];
		XCTAssertEqual(pasteboard.copiedText.length, 2u);
		XCTAssertEqual([pasteboard.copiedText characterAtIndex:0], (unichar)0xDE80);
	} @finally {
		method_setImplementation(method, original);
		PBWebChangesTestPasteboard = nil;
	}
}

@end
