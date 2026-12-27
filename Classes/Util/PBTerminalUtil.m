//
//  PBTerminalUtil.m
//  GitX
//
//  Created by Sven on 07.08.16.
//

#import "PBTerminalUtil.h"
#import "Terminal.h"
#import "iTerm2GeneratedScriptingBridge.h"
#import "GhosttyGeneratedScriptingBridge.h"
#import "PBGitDefaults.h"

#import <AppKit/AppKit.h>

NSString *const PBTerminalHandlerTerminal = @"com.apple.Terminal";
NSString *const PBTerminalHandleriTerm2 = @"com.googlecode.iterm2";
NSString *const PBTerminalHandlerGhostty = @"com.mitchellh.ghostty";

static const NSTimeInterval PBTerminalLaunchedWindowTimeout = 5.0;
static const NSTimeInterval PBTerminalLaunchedWindowPollInterval = 0.05;
static NSString *const PBTerminalGhosttyMinimumVersion = @"1.3.0";

// Scripting Bridge objects answer the standard suite's exists command, but
// sdp omits it from Ghostty's generated classes.
@protocol PBGhosttyScriptObjectExistence
- (BOOL)exists;
@end

@interface PBTerminalUtil () <SBApplicationDelegate>
@property (nonatomic) BOOL appleEventFailed;
@end

@implementation PBTerminalUtil

+ (void)runCommand:(NSString *)command inDirectory:(NSURL *)directory
{
	[[self terminalHandler] runCommand:command inDirectory:directory];
}

+ (instancetype)terminalHandler
{
	static dispatch_once_t onceToken;
	static PBTerminalUtil *term = nil;
	dispatch_once(&onceToken, ^{
		term = [[self alloc] init];
	});
	return term;
}

+ (NSArray<NSString *> *)supportedHandlers
{
	return @[ PBTerminalHandlerTerminal, PBTerminalHandleriTerm2, PBTerminalHandlerGhostty ];
}

+ (NSString *)nameForHandler:(NSString *)bundleIdentifier
{
	if ([bundleIdentifier isEqualToString:PBTerminalHandlerTerminal]) {
		return @"Terminal";
	}
	if ([bundleIdentifier isEqualToString:PBTerminalHandleriTerm2]) {
		return @"iTerm2";
	}
	if ([bundleIdentifier isEqualToString:PBTerminalHandlerGhostty]) {
		return @"Ghostty";
	}
	return nil;
}

+ (BOOL)isHandlerInstalled:(NSString *)bundleIdentifier
{
	if (!bundleIdentifier) {
		return NO;
	}
	return [[NSWorkspace sharedWorkspace] URLForApplicationWithBundleIdentifier:bundleIdentifier] != nil;
}

+ (NSString *)minimumVersionForHandler:(NSString *)bundleIdentifier
{
	if ([bundleIdentifier isEqualToString:PBTerminalHandlerGhostty]) {
		return PBTerminalGhosttyMinimumVersion;
	}
	return nil;
}

+ (BOOL)isVersion:(NSString *)version supportedForHandler:(NSString *)bundleIdentifier
{
	NSString *minimumVersion = [self minimumVersionForHandler:bundleIdentifier];
	if (!minimumVersion) {
		return YES;
	}

	if (!version) {
		return NO;
	}

	// Ghostty nightly builds use a short commit hash for
	// CFBundleShortVersionString rather than a dotted release version.
	static NSRegularExpression *numericVersionPattern;
	static dispatch_once_t onceToken;
	dispatch_once(&onceToken, ^{
		numericVersionPattern = [NSRegularExpression regularExpressionWithPattern:@"^[0-9]+(?:\\.[0-9]+)+$"
																		  options:0
																			error:nil];
	});
	if ([numericVersionPattern firstMatchInString:version options:0 range:NSMakeRange(0, version.length)] == nil) {
		return YES;
	}

	return [version compare:minimumVersion options:NSNumericSearch] != NSOrderedAscending;
}

+ (NSString *)installedVersionForHandler:(NSString *)bundleIdentifier
{
	NSURL *applicationURL = [[NSWorkspace sharedWorkspace] URLForApplicationWithBundleIdentifier:bundleIdentifier];
	if (!applicationURL) {
		return nil;
	}

	NSBundle *bundle = [NSBundle bundleWithURL:applicationURL];
	return [bundle objectForInfoDictionaryKey:@"CFBundleShortVersionString"];
}

+ (BOOL)isHandlerUsable:(NSString *)bundleIdentifier
{
	if (![self isHandlerInstalled:bundleIdentifier]) {
		return NO;
	}

	NSString *minimumVersion = [self minimumVersionForHandler:bundleIdentifier];
	if (!minimumVersion) {
		return YES;
	}

	return [self isVersion:[self installedVersionForHandler:bundleIdentifier] supportedForHandler:bundleIdentifier];
}

+ (nullable NSString *)unavailableReasonForHandler:(NSString *)bundleIdentifier
{
	NSString *name = [self nameForHandler:bundleIdentifier] ?: bundleIdentifier;
	if (![self isHandlerInstalled:bundleIdentifier]) {
		return [NSString stringWithFormat:@"%@ is not installed", name];
	}

	NSString *minimumVersion = [self minimumVersionForHandler:bundleIdentifier];
	if (minimumVersion && ![self isVersion:[self installedVersionForHandler:bundleIdentifier] supportedForHandler:bundleIdentifier]) {
		return [NSString stringWithFormat:@"%@ %@ or newer is required", name, minimumVersion];
	}

	return nil;
}

+ (NSString *)handlerForPreference:(NSString *)bundleIdentifier
{
	if (bundleIdentifier.length == 0) {
		return PBTerminalHandlerTerminal;
	}

	if ([[self supportedHandlers] containsObject:bundleIdentifier]) {
		return bundleIdentifier;
	}

	NSLog(@"Unexpected terminal handler %@, using Terminal", bundleIdentifier);

	return PBTerminalHandlerTerminal;
}

+ (BOOL)handlerSupportsTabs:(NSString *)bundleIdentifier
{
	return [bundleIdentifier isEqualToString:PBTerminalHandleriTerm2] ||
		[bundleIdentifier isEqualToString:PBTerminalHandlerGhostty];
}

+ (NSString *)shellQuote:(NSString *)string
{
	NSString *escaped = [string stringByReplacingOccurrencesOfString:@"'" withString:@"'\\''"];
	return [NSString stringWithFormat:@"'%@'", escaped];
}

+ (NSString *)shellLineForCommand:(NSString *)command inDirectory:(NSURL *)directory
{
	return [NSString stringWithFormat:@"cd %@; tput clear; echo '# Opened by GitX'; %@", [self shellQuote:directory.path], command];
}

+ (PBTerminalSessionPlan)sessionPlanWhenRunning:(BOOL)running hasOpenWindow:(BOOL)hasOpenWindow openAsTab:(BOOL)openAsTab
{
	if (!running) {
		return PBTerminalSessionPlanLaunchedWindow;
	}

	if (openAsTab && hasOpenWindow) {
		return PBTerminalSessionPlanNewTab;
	}

	return PBTerminalSessionPlanNewWindow;
}

- (void)runCommand:(NSString *)command inDirectory:(NSURL *)directory
{
	NSString *terminalHandler = [PBTerminalUtil handlerForPreference:[PBGitDefaults terminalHandler]];
	BOOL ran = NO;

	if ([terminalHandler isEqualToString:PBTerminalHandleriTerm2]) {
		ran = [self runiTerm2Command:command inDirectory:directory];
	} else if ([terminalHandler isEqualToString:PBTerminalHandlerGhostty]) {
		ran = [self runGhosttyCommand:command inDirectory:directory];
	}

	// Fall back to Apple Terminal.
	if (!ran) {
		ran = [self runTerminalCommand:command inDirectory:directory];
	}

	if (!ran) {
		NSLog(@"No usable terminal handler found");
	}
}

- (nullable id)eventDidFail:(const AppleEvent *)event withError:(NSError *)error
{
	self.appleEventFailed = YES;
	NSLog(@"terminal handler error: %@", error);
	return nil;
}

- (BOOL)sendAppleEvent:(void (^)(void))event
{
	self.appleEventFailed = NO;
	event();
	return !self.appleEventFailed;
}

- (BOOL)runTerminalCommand:(NSString *)command inDirectory:(NSURL *)directory
{
	NSString *fullCommand = [PBTerminalUtil shellLineForCommand:command inDirectory:directory];

	TerminalApplication *term = [SBApplication applicationWithBundleIdentifier:PBTerminalHandlerTerminal];
	if (!term)
		return NO;
	term.delegate = self;

	[term doScript:fullCommand in:nil];

	dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
		[term activate];
	});

	return YES;
}

- (BOOL)runiTerm2Command:(NSString *)command inDirectory:(NSURL *)directory
{
	NSString *fullCommand = [PBTerminalUtil shellLineForCommand:command inDirectory:directory];

	iTerm2Application *term = [SBApplication applicationWithBundleIdentifier:PBTerminalHandleriTerm2];
	if (!term)
		return NO;
	term.delegate = self;

	iTerm2Session *session = [self iTerm2SessionForApplication:term];
	if (!session)
		return NO;

	[session writeContentsOfFile:nil text:fullCommand newline:YES];

	dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
		[term activate];
	});

	return YES;
}

- (iTerm2Session *)iTerm2SessionForApplication:(iTerm2Application *)term
{
	BOOL running = [term isRunning];
	BOOL hasOpenWindow = running && [term.currentWindow exists];
	PBTerminalSessionPlan plan = [PBTerminalUtil sessionPlanWhenRunning:running
															hasOpenWindow:hasOpenWindow
																openAsTab:[PBGitDefaults terminalOpenAsTab]];

	switch (plan) {
		case PBTerminalSessionPlanLaunchedWindow:
			return [self iTerm2SessionByLaunching:term];
		case PBTerminalSessionPlanNewTab:
			return [term.currentWindow createTabWithDefaultProfileCommand:nil].currentSession;
		case PBTerminalSessionPlanNewWindow:
			return [term createWindowWithDefaultProfileCommand:nil].currentSession;
	}
}

- (iTerm2Session *)iTerm2SessionByLaunching:(iTerm2Application *)term
{
	[term activate];

	NSDate *giveUp = [NSDate dateWithTimeIntervalSinceNow:PBTerminalLaunchedWindowTimeout];
	while ([giveUp timeIntervalSinceNow] > 0) {
		iTerm2Window *win = term.currentWindow;
		if ([win exists]) {
			return win.currentSession;
		}

		[[NSRunLoop currentRunLoop] runMode:NSDefaultRunLoopMode
								 beforeDate:[NSDate dateWithTimeIntervalSinceNow:PBTerminalLaunchedWindowPollInterval]];
	}

	NSLog(@"iTerm2 opened no window of its own within %g seconds; asking for one", PBTerminalLaunchedWindowTimeout);

	return [term createWindowWithDefaultProfileCommand:nil].currentSession;
}

- (BOOL)runGhosttyCommand:(NSString *)command inDirectory:(NSURL *)directory
{
	NSString *unavailableReason = [PBTerminalUtil unavailableReasonForHandler:PBTerminalHandlerGhostty];
	if (unavailableReason) {
		NSLog(@"Cannot use Ghostty: %@", unavailableReason);
		return NO;
	}

	NSString *shellLine = [PBTerminalUtil shellLineForCommand:command inDirectory:directory];

	GhosttyApplication *term = [SBApplication applicationWithBundleIdentifier:PBTerminalHandlerGhostty];
	if (!term)
		return NO;
	term.delegate = self;

	BOOL running = [term isRunning];
	GhosttyWindow *frontWindow = running && [[term windows] count] > 0 ? term.frontWindow : nil;
	BOOL hasOpenWindow = frontWindow != nil;
	PBTerminalSessionPlan plan = [PBTerminalUtil sessionPlanWhenRunning:running
														  hasOpenWindow:hasOpenWindow
															  openAsTab:[PBGitDefaults terminalOpenAsTab]];
	NSDictionary *configuration = nil;

	switch (plan) {
		case PBTerminalSessionPlanLaunchedWindow:
			return [self runGhosttyInput:shellLine inLaunchedWindowOfApplication:term directory:directory];
		case PBTerminalSessionPlanNewTab:
			configuration = [self ghosttyConfigurationForInput:shellLine inDirectory:directory];
			self.appleEventFailed = NO;
			if (![term newTabIn:frontWindow withConfiguration:configuration] || self.appleEventFailed)
				return NO;
			break;
		case PBTerminalSessionPlanNewWindow:
			configuration = [self ghosttyConfigurationForInput:shellLine inDirectory:directory];
			self.appleEventFailed = NO;
			if (![term newWindowWithConfiguration:configuration] || self.appleEventFailed)
				return NO;
			break;
	}

	dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
		[term activate];
	});

	return YES;
}

- (BOOL)runGhosttyInput:(NSString *)input inLaunchedWindowOfApplication:(GhosttyApplication *)term directory:(NSURL *)directory
{
	return [self runGhosttyInput:input
		inLaunchedWindowOfApplication:term
							directory:directory
							  timeout:PBTerminalLaunchedWindowTimeout
						 pollInterval:PBTerminalLaunchedWindowPollInterval];
}

- (BOOL)runGhosttyInput:(NSString *)input
	inLaunchedWindowOfApplication:(GhosttyApplication *)term
						directory:(NSURL *)directory
						  timeout:(NSTimeInterval)timeout
					 pollInterval:(NSTimeInterval)pollInterval
{
	[term activate];

	NSDate *giveUp = [NSDate dateWithTimeIntervalSinceNow:timeout];
	for (;;) {
		if ([[term windows] count] > 0) {
			GhosttyTerminal *terminal = term.frontWindow.selectedTab.focusedTerminal;
			if (terminal && [(id<PBGhosttyScriptObjectExistence>)terminal exists]) {
				// input text is framed as a paste, so a trailing newline in it
				// would sit in the shell buffer unsubmitted; send Return apart.
				if (![self sendAppleEvent:^{
						[term inputText:input to:terminal];
					}])
					return NO;
				if (![self sendAppleEvent:^{
						[term sendKey:@"enter" action:GhosttyInputActionPress modifiers:@"" to:terminal];
					}])
					return NO;
				return YES;
			}
		}

		NSTimeInterval remaining = [giveUp timeIntervalSinceNow];
		if (remaining <= 0)
			break;
		if (pollInterval > 0) {
			[[NSRunLoop currentRunLoop] runMode:NSDefaultRunLoopMode
									 beforeDate:[NSDate dateWithTimeIntervalSinceNow:MIN(pollInterval, remaining)]];
		}
	}

	NSLog(@"Ghostty opened no window of its own within %g seconds; asking for one", timeout);

	NSDictionary *configuration = [self ghosttyConfigurationForInput:input inDirectory:directory];
	self.appleEventFailed = NO;
	GhosttyWindow *window = [term newWindowWithConfiguration:configuration];
	return window != nil && !self.appleEventFailed;
}

// Scripting Bridge spells the surface configuration record fields after the
// sdef property names, not the Cocoa keys Ghostty receives on the wire.
- (NSDictionary *)ghosttyConfigurationForInput:(NSString *)input inDirectory:(NSURL *)directory
{
	NSMutableDictionary *configuration = [NSMutableDictionary dictionary];
	if (directory.path)
		configuration[@"initialWorkingDirectory"] = directory.path;
	configuration[@"initialInput"] = [input stringByAppendingString:@"\n"];
	return configuration;
}

@end
