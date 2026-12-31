//  PBWebController.m
//  GitX

#import "PBWebController.h"
#import "PBGitRepository.h"
#import "PBGitRepository_PBGitBinarySupport.h"
#import "PBGitXProtocol.h"
#import "PBGitDefaults.h"

#include <SystemConfiguration/SCNetworkReachability.h>

@interface PBWebControllerCompatibility () <WebUIDelegate, WebFrameLoadDelegate, WebResourceLoadDelegate>
@end

@interface PBWebControllerCompatibility (PBWebNotifications)
- (void)preferencesChangedWithNotification:(NSNotification *)theNotification;
- (void)windowWillStartLiveResizeWithNotification:(NSNotification *)notification;
- (void)windowDidEndLiveResizeWithNotification:(NSNotification *)notification;
@end

@implementation PBWebControllerCompatibility

@synthesize startFile, repository;

- (void)awakeFromNib
{
	NSString *path = [NSString stringWithFormat:@"html/views/%@", startFile];
	NSString *file = [[NSBundle mainBundle] pathForResource:@"index" ofType:@"html" inDirectory:path];
	NSURLRequest *request = [NSURLRequest requestWithURL:[NSURL fileURLWithPath:file]];
	callbacks = [NSMapTable mapTableWithKeyOptions:(NSPointerFunctionsObjectPointerPersonality | NSPointerFunctionsStrongMemory) valueOptions:(NSPointerFunctionsObjectPointerPersonality | NSPointerFunctionsStrongMemory)];

	NSNotificationCenter *nc = [NSNotificationCenter defaultCenter];
	[nc addObserver:self
		   selector:@selector(preferencesChangedWithNotification:)
			   name:NSUserDefaultsDidChangeNotification
			 object:nil];

	[nc addObserver:self
		   selector:@selector(windowWillStartLiveResizeWithNotification:)
			   name:NSWindowWillStartLiveResizeNotification
			 object:self.view.window];

	[nc addObserver:self
		   selector:@selector(windowDidEndLiveResizeWithNotification:)
			   name:NSWindowDidEndLiveResizeNotification
			 object:self.view.window];

	[nc addObserver:self
		   selector:@selector(effectiveAppearanceDidChange:)
			   name:PBEffectiveAppearanceChanged
			 object:nil];

	finishedLoading = NO;

	[self.view setDrawsBackground:NO];

	[self.view setUIDelegate:self];
	[self.view setFrameLoadDelegate:self];
	[self.view setResourceLoadDelegate:self];
	[self.view.preferences setDefaultFontSize:(int)[NSFont systemFontSize]];
	[self.view.mainFrame loadRequest:request];
}

- (WebScriptObject *)script
{
	return self.view.windowScriptObject;
}

- (void)effectiveAppearanceDidChange:(NSNotification *)notif
{
	NSString *mode = [NSApp isDarkMode] ? @"DARK" : @"LIGHT";
	[self.script callWebScriptMethod:@"setAppearance" withArguments:@[ mode ]];
}

- (void)closeView
{
	if (self.view) {
		[[self script] setValue:nil forKey:@"Controller"];
		[self.view close];
	}

	[[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)pb_markFinishedLoading
{
	finishedLoading = YES;
}

#pragma mark Delegate methods

- (void)webView:(WebView *)webView addMessageToConsole:(NSDictionary *)dictionary
{
	NSLog(@"Error from webkit: %@", dictionary);
}

- (NSURLRequest *)webView:(WebView *)sender
				 resource:(id)identifier
		  willSendRequest:(NSURLRequest *)request
		 redirectResponse:(NSURLResponse *)redirectResponse
		   fromDataSource:(WebDataSource *)dataSource
{
	if (!self.repository)
		return request;

	if ([PBGitXProtocol canInitWithRequest:request]) {
		NSMutableURLRequest *newRequest = [request mutableCopy];
		[newRequest setRepository:self.repository];
		return newRequest;
	}

	return request;
}

+ (BOOL)isSelectorExcludedFromWebScript:(SEL)aSelector
{
	return NO;
}

+ (BOOL)isKeyExcludedFromWebScript:(const char *)name
{
	return NO;
}

#pragma mark Functions to be used from JavaScript

- (void)log:(NSString *)logMessage
{
	NSLog(@"%@", logMessage);
}

- (BOOL)isReachable:(NSString *)hostname
{
	SCNetworkReachabilityRef target;
	SCNetworkConnectionFlags flags = 0;
	Boolean reachable;
	target = SCNetworkReachabilityCreateWithName(NULL, [hostname cStringUsingEncoding:NSASCIIStringEncoding]);
	reachable = SCNetworkReachabilityGetFlags(target, &flags);
	CFRelease(target);

	if (!reachable)
		return FALSE;

	// If a connection is required, then it's not reachable
	if (flags & (kSCNetworkFlagsConnectionRequired | kSCNetworkFlagsConnectionAutomatic | kSCNetworkFlagsInterventionRequired))
		return FALSE;

	return flags > 0;
}

#pragma mark Using async function from JS

- (void)runCommand:(WebScriptObject *)arguments inRepository:(PBGitRepository *)repo callBack:(WebScriptObject *)callBack
{
	// The JS bridge does not handle JS Arrays, even though the docs say it does. So, we convert it ourselves.
	int length = [[arguments valueForKey:@"length"] intValue];
	NSMutableArray *realArguments = [NSMutableArray arrayWithCapacity:length];
	int i = 0;
	for (i = 0; i < length; i++)
		[realArguments addObject:[arguments webScriptValueAtIndex:i]];

	PBTask *task = [repo taskWithArguments:realArguments];
	[task performTaskWithCompletionHandler:^(NSData *_Nullable readData, NSError *_Nullable error) {
		if (error) {
			/* FIXME: Might want to inform the JS that something went wrong */
			NSLog(@"error: %@", error);
			return;
		}
		[callBack callWebScriptMethod:@"call" withArguments:@[ @"", readData ]];
	}];
}

- (void)preferencesChanged
{
}

- (void)makeWebViewFirstResponder
{
	[self.view.window makeFirstResponder:self.view];
}


#pragma mark - Notifications

- (NSRect)frameForWebView
{
	return self.view.superview.bounds;
}

@end

void PBWebControllerExposeToScript(PBWebControllerCompatibility *controller)
{
	id script = controller.view.windowScriptObject;
	[script setValue:controller forKey:@"Controller"];
}

BOOL PBWebControllerIsExternalRequest(id request)
{
	NSString *scheme = [[request URL] scheme];
	return [scheme compare:@"http"] == NSOrderedSame || [scheme compare:@"https"] == NSOrderedSame;
}

void PBWebControllerOpenExternalRequest(id listener, id request)
{
	[listener ignore];
	[[NSWorkspace sharedWorkspace] openURL:[request URL]];
}

void PBWebControllerUseNavigation(id listener)
{
	[listener use];
}
