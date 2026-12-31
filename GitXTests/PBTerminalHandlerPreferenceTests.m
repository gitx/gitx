//
//  PBTerminalHandlerPreferenceTests.m
//  GitXTests
//

#import <XCTest/XCTest.h>
#import "PBTerminalUtil.h"
#import "PBGitDefaults.h"
#import "GhosttyGeneratedScriptingBridge.h"

@interface PBTerminalUtil (PBGhosttyTesting)
- (BOOL)runGhosttyInput:(NSString *)input
	inLaunchedWindowOfApplication:(GhosttyApplication *)term
						directory:(NSURL *)directory
						  timeout:(NSTimeInterval)timeout
					 pollInterval:(NSTimeInterval)pollInterval;
- (NSDictionary *)ghosttyConfigurationForInput:(NSString *)input inDirectory:(NSURL *)directory;
- (nullable id)eventDidFail:(const AppleEvent *)event withError:(NSError *)error;
+ (BOOL)isVersion:(NSString *)version supportedForHandler:(NSString *)bundleIdentifier;
+ (NSString *)minimumVersionForHandler:(NSString *)bundleIdentifier;
- (void)runCommand:(NSString *)command inDirectory:(NSURL *)directory;
@end

@interface PBTerminalVersionOverride : PBTerminalUtil
@end

@implementation PBTerminalVersionOverride
+ (NSString *)minimumVersionForHandler:(NSString *)bundleIdentifier
{
	return @"2.0";
}
@end

@interface PBTerminalDispatchProbe : PBTerminalUtil
@property (nonatomic, strong) NSMutableArray<NSString *> *calls;
@property (nonatomic, strong) id receivedCommand;
@property (nonatomic, strong) id receivedDirectory;
@property BOOL handled;
@end

@implementation PBTerminalDispatchProbe
- (BOOL)runiTerm2Command:(NSString *)command inDirectory:(NSURL *)directory
{
	[self.calls addObject:@"iTerm2"];
	self.receivedCommand = command;
	self.receivedDirectory = directory;
	return self.handled;
}
- (BOOL)runGhosttyCommand:(NSString *)command inDirectory:(NSURL *)directory
{
	[self.calls addObject:@"Ghostty"];
	self.receivedCommand = command;
	self.receivedDirectory = directory;
	return self.handled;
}
- (BOOL)runTerminalCommand:(NSString *)command inDirectory:(NSURL *)directory
{
	[self.calls addObject:@"Terminal"];
	self.receivedCommand = command;
	self.receivedDirectory = directory;
	return YES;
}
@end

@interface PBTerminalHandlersOverride : PBTerminalUtil
@end

@implementation PBTerminalHandlersOverride
+ (NSArray<NSString *> *)supportedHandlers
{
	return @[ @"example.custom" ];
}
@end

@interface PBStubGhosttyTerminal : NSObject
@property (nonatomic) BOOL exists;
@end

@implementation PBStubGhosttyTerminal

- (instancetype)init
{
	if ((self = [super init])) {
		_exists = YES;
	}
	return self;
}

@end

@interface PBStubGhosttyTab : NSObject
@property (nonatomic, strong) PBStubGhosttyTerminal *focusedTerminal;
@end

@implementation PBStubGhosttyTab
@end

@interface PBStubGhosttyWindow : NSObject
@property (nonatomic, strong) PBStubGhosttyTab *selectedTab;
@end

@implementation PBStubGhosttyWindow
@end

@interface PBStubGhosttyApplication : NSObject
@property (nonatomic, copy) NSArray * (^windowsProvider)(void);
@property (nonatomic, strong) id frontWindow;
@property (nonatomic, copy) GhosttyWindow * (^newWindowProvider)(NSDictionary *configuration);
@property (nonatomic, copy) void (^inputTextHandler)(NSString *text, id terminal);
@property (nonatomic, copy) void (^sendKeyHandler)(NSString *key, GhosttyInputAction action, NSString *modifiers, id terminal);
@property (nonatomic) NSInteger activateCount;
@property (nonatomic) NSInteger newWindowCallCount;
@property (nonatomic, copy) NSDictionary *lastWindowConfiguration;
@end

@implementation PBStubGhosttyApplication

- (void)activate
{
	self.activateCount++;
}

- (NSArray *)windows
{
	return self.windowsProvider ? self.windowsProvider() : @[];
}

- (void)inputText:(NSString *)text to:(id)terminal
{
	if (self.inputTextHandler)
		self.inputTextHandler(text, terminal);
}

- (GhosttyWindow *)newWindowWithConfiguration:(NSDictionary *)configuration
{
	self.newWindowCallCount++;
	self.lastWindowConfiguration = configuration;
	return self.newWindowProvider ? self.newWindowProvider(configuration) : nil;
}

- (void)sendKey:(NSString *)key action:(GhosttyInputAction)action modifiers:(NSString *)modifiers to:(id)terminal
{
	if (self.sendKeyHandler)
		self.sendKeyHandler(key, action, modifiers, terminal);
}

@end

@interface PBTerminalHandlerPreferenceTests : XCTestCase
@end

@implementation PBTerminalHandlerPreferenceTests

// Each handler needs its own Scripting Bridge header and its own API, so the
// menu can only offer the ones GitX actually knows how to drive. Terminal comes
// first because it is the registered default and the fallback.
- (void)testTheOfferedHandlersAreTheOnesGitXCanDrive
{
	NSArray<NSString *> *handlers = [PBTerminalUtil supportedHandlers];

	XCTAssertEqualObjects(handlers, (@[ @"com.apple.Terminal", @"com.googlecode.iterm2", @"com.mitchellh.ghostty" ]));
}

- (void)testEverySupportedHandlerHasANameToShow
{
	for (NSString *handler in [PBTerminalUtil supportedHandlers]) {
		XCTAssertNotNil([PBTerminalUtil nameForHandler:handler], @"%@ has no display name", handler);
	}
}

- (void)testAHandlerGitXCannotDriveHasNoName
{
	XCTAssertNil([PBTerminalUtil nameForHandler:@"com.example.someterminal"]);
	XCTAssertNil([PBTerminalUtil nameForHandler:nil]);
	unichar invalidIdentifier[] = { 'x', 0xD800 };
	NSString *handler = [NSString stringWithCharacters:invalidIdentifier length:2];
	XCTAssertNil([PBTerminalUtil nameForHandler:handler]);
	XCTAssertFalse([PBTerminalUtil handlerSupportsTabs:handler]);
}

- (void)testVersionComparisonUsesSubclassMinimum
{
	XCTAssertFalse([PBTerminalVersionOverride isVersion:@"1.9" supportedForHandler:@"anything"]);
	XCTAssertTrue([PBTerminalVersionOverride isVersion:@"2.0" supportedForHandler:@"anything"]);
}

- (void)testHandlerPreferenceUsesSubclassHandlerListAndPreservesIdentity
{
	NSMutableString *handler = [NSMutableString stringWithString:@"example.custom"];
	XCTAssertEqual([PBTerminalHandlersOverride handlerForPreference:handler], handler);
}

- (void)testTerminalDispatchUsesRequestedHandlerAndFallsBackOnFailure
{
	NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
	id original = [defaults persistentDomainForName:NSBundle.mainBundle.bundleIdentifier][@"PBTerminalHandler"];
	@try {
		PBTerminalDispatchProbe *util = [PBTerminalDispatchProbe new];
		util.calls = [NSMutableArray array];
		NSMutableString *command = [NSMutableString stringWithString:@"git status"];
		NSURL *directory = [NSURL fileURLWithPath:@"/tmp"];
		[PBGitDefaults setTerminalHandler:@"com.googlecode.iterm2"];
		util.handled = NO;
		[util runCommand:command inDirectory:directory];
		XCTAssertEqualObjects(util.calls, (@[ @"iTerm2", @"Terminal" ]));
		XCTAssertEqual(util.receivedCommand, command);
		XCTAssertEqual(util.receivedDirectory, directory);

		[util.calls removeAllObjects];
		[PBGitDefaults setTerminalHandler:@"com.mitchellh.ghostty"];
		util.handled = YES;
		[util runCommand:nil inDirectory:nil];
		XCTAssertEqualObjects(util.calls, (@[ @"Ghostty" ]));
		XCTAssertNil(util.receivedCommand);
		XCTAssertNil(util.receivedDirectory);
	} @finally {
		if (original)
			[defaults setObject:original forKey:@"PBTerminalHandler"];
		else
			[defaults removeObjectForKey:@"PBTerminalHandler"];
	}
}

- (void)testASupportedPreferenceIsUsedAsItStands
{
	for (NSString *handler in [PBTerminalUtil supportedHandlers]) {
		XCTAssertEqualObjects([PBTerminalUtil handlerForPreference:handler], handler);
	}
}

// The default is written by hand today, so it can hold anything at all. It used
// to reach -runCommand:inDirectory: unchecked, which logged and then ran
// Terminal anyway; normalizing it here is what lets the popup show a real
// selection rather than an empty one.
- (void)testAPreferenceGitXCannotDriveFallsBackToTerminal
{
	XCTAssertEqualObjects([PBTerminalUtil handlerForPreference:@"com.example.someterminal"], @"com.apple.Terminal");
}

- (void)testAMissingOrEmptyPreferenceFallsBackToTerminal
{
	XCTAssertEqualObjects([PBTerminalUtil handlerForPreference:nil], @"com.apple.Terminal");
	XCTAssertEqualObjects([PBTerminalUtil handlerForPreference:@""], @"com.apple.Terminal");
}

// Opening a tab rides on a handler Apple Event that Terminal.app has no
// equivalent for, so the preference must stay shut for Terminal.
- (void)testHandlersThatCanOpenTabsSupportTabs
{
	XCTAssertTrue([PBTerminalUtil handlerSupportsTabs:@"com.googlecode.iterm2"]);
	XCTAssertTrue([PBTerminalUtil handlerSupportsTabs:@"com.mitchellh.ghostty"]);
	XCTAssertFalse([PBTerminalUtil handlerSupportsTabs:@"com.apple.Terminal"]);
}

- (void)testAHandlerGitXCannotDriveDoesNotSupportTabs
{
	XCTAssertFalse([PBTerminalUtil handlerSupportsTabs:@"com.example.someterminal"]);
	XCTAssertFalse([PBTerminalUtil handlerSupportsTabs:nil]);
}

// A handler that is not running opens a window of its own as it launches, so
// asking it for one as well leaves the user with two sessions. Neither the tab
// preference nor a stale window count makes any difference to that.
- (void)testAHandlerThatIsNotRunningIsLeftToOpenItsOwnWindow
{
	XCTAssertEqual([PBTerminalUtil sessionPlanWhenRunning:NO hasOpenWindow:NO openAsTab:NO], PBTerminalSessionPlanLaunchedWindow);
	XCTAssertEqual([PBTerminalUtil sessionPlanWhenRunning:NO hasOpenWindow:NO openAsTab:YES], PBTerminalSessionPlanLaunchedWindow);
	XCTAssertEqual([PBTerminalUtil sessionPlanWhenRunning:NO hasOpenWindow:YES openAsTab:YES], PBTerminalSessionPlanLaunchedWindow);
}

- (void)testARunningHandlerWithAWindowTakesATabOnlyWhenAsked
{
	XCTAssertEqual([PBTerminalUtil sessionPlanWhenRunning:YES hasOpenWindow:YES openAsTab:YES], PBTerminalSessionPlanNewTab);
	XCTAssertEqual([PBTerminalUtil sessionPlanWhenRunning:YES hasOpenWindow:YES openAsTab:NO], PBTerminalSessionPlanNewWindow);
}

- (void)testARunningHandlerWithNoWindowGetsANewOne
{
	XCTAssertEqual([PBTerminalUtil sessionPlanWhenRunning:YES hasOpenWindow:NO openAsTab:YES], PBTerminalSessionPlanNewWindow);
	XCTAssertEqual([PBTerminalUtil sessionPlanWhenRunning:YES hasOpenWindow:NO openAsTab:NO], PBTerminalSessionPlanNewWindow);
}

// `clear` emits ESC[3J before it clears the screen, which throws away the
// scrollback and makes iTerm2 interrupt the new session to ask whether that
// should be allowed. `tput clear` emits only the screen clear, which is all
// GitX wants in a session it has just opened.
- (void)testTheOpeningLineClearsTheScreenWithoutDiscardingScrollback
{
	NSString *line = [PBTerminalUtil shellLineForCommand:@"git status" inDirectory:[NSURL fileURLWithPath:@"/tmp/repo"]];

	XCTAssertTrue([line containsString:@"tput clear"], @"%@", line);
	XCTAssertFalse([line containsString:@"; clear"], @"%@", line);
}

- (void)testTheOpeningLineEntersTheDirectoryAndRunsTheCommand
{
	NSString *line = [PBTerminalUtil shellLineForCommand:@"git status" inDirectory:[NSURL fileURLWithPath:@"/tmp/repo"]];

	XCTAssertTrue([line hasPrefix:@"cd '/tmp/repo';"], @"%@", line);
	XCTAssertTrue([line hasSuffix:@"git status"], @"%@", line);
}

- (void)testTheOpeningLineQuotesTheDirectoryLiterally
{
	NSString *line = [PBTerminalUtil shellLineForCommand:@"git status" inDirectory:[NSURL fileURLWithPath:@"/tmp/$(id) `id` it's"]];

	XCTAssertTrue([line hasPrefix:@"cd '/tmp/$(id) `id` it'\\''s';"], @"%@", line);
}

- (void)testTheShellEntersADirectoryWhoseNameLooksLikeShellSyntax
{
	NSURL *parent = [[NSURL fileURLWithPath:NSTemporaryDirectory()] URLByAppendingPathComponent:[NSUUID UUID].UUIDString];
	NSURL *directory = [parent URLByAppendingPathComponent:@"$(echo injected) `echo injected` it's \"quoted\""];
	XCTAssertTrue([[NSFileManager defaultManager] createDirectoryAtURL:directory withIntermediateDirectories:YES attributes:nil error:nil]);

	NSTask *task = [[NSTask alloc] init];
	task.executableURL = [NSURL fileURLWithPath:@"/bin/sh"];
	task.arguments = @[ @"-c", [PBTerminalUtil shellLineForCommand:@"pwd" inDirectory:directory] ];
	task.environment = @{@"TERM" : @"dumb"};
	NSPipe *output = [NSPipe pipe];
	task.standardOutput = output;
	task.standardError = [NSFileHandle fileHandleWithNullDevice];
	XCTAssertTrue([task launchAndReturnError:nil]);
	NSData *data = [output.fileHandleForReading readDataToEndOfFile];
	[task waitUntilExit];
	[[NSFileManager defaultManager] removeItemAtURL:parent error:nil];

	NSString *printed = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
	NSString *lastLine = [[printed stringByTrimmingCharactersInSet:[NSCharacterSet newlineCharacterSet]] componentsSeparatedByString:@"\n"].lastObject;
	XCTAssertEqualObjects(lastLine, directory.path);
}

- (void)testAnApplicationThatIsNotInstalledIsNotReportedAsInstalled
{
	XCTAssertFalse([PBTerminalUtil isHandlerInstalled:@"com.example.someterminal"]);
	XCTAssertFalse([PBTerminalUtil isHandlerInstalled:nil]);
}

// Terminal.app ships with macOS, so the fallback is always available. If this
// ever fails the popup would be offering a handler that cannot be launched.
- (void)testTerminalIsInstalled
{
	XCTAssertTrue([PBTerminalUtil isHandlerInstalled:@"com.apple.Terminal"]);
}

// Ghostty only gained its scripting dictionary in 1.3.0; 1.2.3 has no
// application interface for GitX to drive.
- (void)testGhosttyRequiresAScriptingCapableVersion
{
	XCTAssertFalse([PBTerminalUtil isVersion:@"1.2.3" supportedForHandler:@"com.mitchellh.ghostty"]);
	XCTAssertTrue([PBTerminalUtil isVersion:@"1.3.0" supportedForHandler:@"com.mitchellh.ghostty"]);
	XCTAssertTrue([PBTerminalUtil isVersion:@"1.4.0" supportedForHandler:@"com.mitchellh.ghostty"]);
	XCTAssertFalse([PBTerminalUtil isVersion:nil supportedForHandler:@"com.mitchellh.ghostty"]);
}

// Ghostty nightly builds report a committing hash instead of a release number.
- (void)testGhosttyNightlyCommitHashesAreAccepted
{
	XCTAssertTrue([PBTerminalUtil isVersion:@"0a1b2c3" supportedForHandler:@"com.mitchellh.ghostty"]);
	XCTAssertTrue([PBTerminalUtil isVersion:@"deadbeef" supportedForHandler:@"com.mitchellh.ghostty"]);
}

- (void)testHandlersWithoutAMinimumVersionAcceptAnyInstalledBuild
{
	XCTAssertTrue([PBTerminalUtil isVersion:@"1.0" supportedForHandler:@"com.apple.Terminal"]);
	XCTAssertTrue([PBTerminalUtil isVersion:nil supportedForHandler:@"com.apple.Terminal"]);
}

- (void)testAHandlerGitXCannotDriveIsNotUsable
{
	XCTAssertFalse([PBTerminalUtil isHandlerUsable:@"com.example.someterminal"]);
	XCTAssertNotNil([PBTerminalUtil unavailableReasonForHandler:@"com.example.someterminal"]);
}

- (void)testAGhosttyTerminalThatDoesNotExistYetIsSkippedWhilePolling
{
	PBTerminalUtil *util = [[PBTerminalUtil alloc] init];
	PBStubGhosttyApplication *stub = [[PBStubGhosttyApplication alloc] init];
	PBStubGhosttyWindow *window = [[PBStubGhosttyWindow alloc] init];
	PBStubGhosttyTab *tab = [[PBStubGhosttyTab alloc] init];
	PBStubGhosttyTerminal *missingTerminal = [[PBStubGhosttyTerminal alloc] init];
	missingTerminal.exists = NO;
	PBStubGhosttyTerminal *terminal = [[PBStubGhosttyTerminal alloc] init];
	window.selectedTab = tab;
	stub.frontWindow = window;

	__block NSInteger polls = 0;
	__block id inputTerminal = nil;
	stub.windowsProvider = ^NSArray * {
		polls++;
		tab.focusedTerminal = (polls == 1 ? missingTerminal : terminal);
		return @[ window ];
	};
	stub.inputTextHandler = ^(NSString *text, id target) {
		inputTerminal = target;
	};

	BOOL delivered = [util runGhosttyInput:@"line"
			 inLaunchedWindowOfApplication:(GhosttyApplication *)stub
								 directory:[NSURL fileURLWithPath:@"/tmp/repo"]
								   timeout:1.0
							  pollInterval:0.0];

	XCTAssertTrue(delivered);
	XCTAssertEqual(polls, 2);
	XCTAssertTrue(inputTerminal == terminal);
}

- (void)testGhosttyConfigurationCarriesWorkingDirectoryAndQuotedInputWithNewline
{
	PBTerminalUtil *util = [[PBTerminalUtil alloc] init];
	NSURL *directory = [NSURL fileURLWithPath:@"/tmp/$(id) `id` it's"];
	NSString *shellLine = [PBTerminalUtil shellLineForCommand:@"git status" inDirectory:directory];

	NSDictionary *configuration = [util ghosttyConfigurationForInput:shellLine inDirectory:directory];

	XCTAssertEqual(configuration.count, 2u);
	XCTAssertEqualObjects(configuration[@"initialWorkingDirectory"], directory.path);
	XCTAssertEqualObjects(configuration[@"initialInput"], [shellLine stringByAppendingString:@"\n"]);
	XCTAssertTrue([configuration[@"initialInput"] hasSuffix:@"\n"]);
	XCTAssertTrue([configuration[@"initialInput"] containsString:@"'/tmp/$(id) `id` it'\\''s';"], @"%@", configuration[@"initialInput"]);
	XCTAssertTrue([configuration[@"initialInput"] containsString:@"git status"], @"%@", configuration[@"initialInput"]);
}

// A freshly launched Ghostty opens its own window asynchronously. GitX waits
// for a focused terminal in it, then delivers the shell line and Return as two
// separate events because pasted input is not submitted on its own.
- (void)testGhosttyLaunchedWindowPollsForTerminalThenSendsInputFollowedByReturn
{
	PBTerminalUtil *util = [[PBTerminalUtil alloc] init];
	PBStubGhosttyApplication *stub = [[PBStubGhosttyApplication alloc] init];
	PBStubGhosttyWindow *window = [[PBStubGhosttyWindow alloc] init];
	PBStubGhosttyTab *tab = [[PBStubGhosttyTab alloc] init];
	PBStubGhosttyTerminal *terminal = [[PBStubGhosttyTerminal alloc] init];
	window.selectedTab = tab;
	stub.frontWindow = window;

	__block NSInteger polls = 0;
	stub.windowsProvider = ^NSArray * {
		polls++;
		if (polls == 1)
			return @[];
		if (polls == 2)
			return @[ window ];
		tab.focusedTerminal = terminal;
		return @[ window ];
	};

	NSMutableArray<NSString *> *events = [NSMutableArray array];
	__block id inputTerminal = nil;
	__block id enterTerminal = nil;
	stub.inputTextHandler = ^(NSString *text, id target) {
		[events addObject:[NSString stringWithFormat:@"input:%@", text]];
		inputTerminal = target;
	};
	stub.sendKeyHandler = ^(NSString *key, GhosttyInputAction action, NSString *modifiers, id target) {
		[events addObject:[NSString stringWithFormat:@"key:%@:%d:%@", key, (int)action, modifiers]];
		enterTerminal = target;
	};

	NSURL *directory = [NSURL fileURLWithPath:@"/tmp/repo"];
	BOOL delivered = [util runGhosttyInput:@"cd '/tmp/repo'; git status"
			 inLaunchedWindowOfApplication:(GhosttyApplication *)stub
								 directory:directory
								   timeout:1.0
							  pollInterval:0.0];

	XCTAssertTrue(delivered);
	XCTAssertEqual(polls, 3);
	XCTAssertEqual(stub.activateCount, 1);
	NSString *expectedEnter = [NSString stringWithFormat:@"key:enter:%d:", (int)GhosttyInputActionPress];
	XCTAssertEqualObjects(events, (@[ @"input:cd '/tmp/repo'; git status", expectedEnter ]));
	XCTAssertTrue(inputTerminal == terminal);
	XCTAssertTrue(enterTerminal == terminal);
	XCTAssertEqual(stub.newWindowCallCount, 0);
}

- (void)testGhosttyLaunchedWindowCreatesAWindowAtTimeoutWithConfiguration
{
	PBTerminalUtil *util = [[PBTerminalUtil alloc] init];
	PBStubGhosttyApplication *stub = [[PBStubGhosttyApplication alloc] init];
	PBStubGhosttyWindow *window = [[PBStubGhosttyWindow alloc] init];
	stub.windowsProvider = ^NSArray * {
		return @[];
	};
	stub.newWindowProvider = ^GhosttyWindow *(NSDictionary *configuration) {
		return (GhosttyWindow *)window;
	};

	NSURL *directory = [NSURL fileURLWithPath:@"/tmp/repo"];
	NSString *input = @"cd '/tmp/repo'; git status";
	BOOL delivered = [util runGhosttyInput:input
			 inLaunchedWindowOfApplication:(GhosttyApplication *)stub
								 directory:directory
								   timeout:0.0
							  pollInterval:0.0];

	XCTAssertTrue(delivered);
	XCTAssertEqual(stub.activateCount, 1);
	XCTAssertEqual(stub.newWindowCallCount, 1);
	XCTAssertEqualObjects(stub.lastWindowConfiguration[@"initialWorkingDirectory"], directory.path);
	XCTAssertEqualObjects(stub.lastWindowConfiguration[@"initialInput"], [input stringByAppendingString:@"\n"]);
}

- (void)testGhosttyLaunchedWindowReportsFailureWhenNewWindowIsNotCreated
{
	PBTerminalUtil *util = [[PBTerminalUtil alloc] init];
	PBStubGhosttyApplication *stub = [[PBStubGhosttyApplication alloc] init];
	stub.windowsProvider = ^NSArray * {
		return @[];
	};
	stub.newWindowProvider = ^GhosttyWindow *(NSDictionary *configuration) {
		return nil;
	};

	BOOL delivered = [util runGhosttyInput:@"line"
			 inLaunchedWindowOfApplication:(GhosttyApplication *)stub
								 directory:[NSURL fileURLWithPath:@"/tmp/repo"]
								   timeout:0.0
							  pollInterval:0.0];

	XCTAssertFalse(delivered);
	XCTAssertEqual(stub.newWindowCallCount, 1);
}

- (void)testGhosttyLaunchedWindowReportsFailureWhenNewWindowDeliveryFails
{
	PBTerminalUtil *util = [[PBTerminalUtil alloc] init];
	PBStubGhosttyApplication *stub = [[PBStubGhosttyApplication alloc] init];
	PBStubGhosttyWindow *window = [[PBStubGhosttyWindow alloc] init];
	NSError *error = [NSError errorWithDomain:@"net.phere.GitXTests" code:1 userInfo:nil];
	stub.windowsProvider = ^NSArray * {
		return @[];
	};
	stub.newWindowProvider = ^GhosttyWindow *(NSDictionary *configuration) {
		[util eventDidFail:NULL withError:error];
		return (GhosttyWindow *)window;
	};

	BOOL delivered = [util runGhosttyInput:@"line"
			 inLaunchedWindowOfApplication:(GhosttyApplication *)stub
								 directory:[NSURL fileURLWithPath:@"/tmp/repo"]
								   timeout:0.0
							  pollInterval:0.0];

	XCTAssertFalse(delivered);
}

- (void)testGhosttyLaunchedWindowReportsFailureWhenInputTextDeliveryFails
{
	PBTerminalUtil *util = [[PBTerminalUtil alloc] init];
	PBStubGhosttyApplication *stub = [[PBStubGhosttyApplication alloc] init];
	PBStubGhosttyWindow *window = [[PBStubGhosttyWindow alloc] init];
	PBStubGhosttyTab *tab = [[PBStubGhosttyTab alloc] init];
	tab.focusedTerminal = [[PBStubGhosttyTerminal alloc] init];
	window.selectedTab = tab;
	stub.frontWindow = window;
	stub.windowsProvider = ^NSArray * {
		return @[ window ];
	};

	__block NSInteger keyCalls = 0;
	NSError *error = [NSError errorWithDomain:@"net.phere.GitXTests" code:2 userInfo:nil];
	stub.inputTextHandler = ^(NSString *text, id target) {
		[util eventDidFail:NULL withError:error];
	};
	stub.sendKeyHandler = ^(NSString *key, GhosttyInputAction action, NSString *modifiers, id target) {
		keyCalls++;
	};

	BOOL delivered = [util runGhosttyInput:@"line"
			 inLaunchedWindowOfApplication:(GhosttyApplication *)stub
								 directory:[NSURL fileURLWithPath:@"/tmp/repo"]
								   timeout:0.0
							  pollInterval:0.0];

	XCTAssertFalse(delivered);
	XCTAssertEqual(keyCalls, 0);
}

- (void)testGhosttyLaunchedWindowReportsFailureWhenReturnDeliveryFails
{
	PBTerminalUtil *util = [[PBTerminalUtil alloc] init];
	PBStubGhosttyApplication *stub = [[PBStubGhosttyApplication alloc] init];
	PBStubGhosttyWindow *window = [[PBStubGhosttyWindow alloc] init];
	PBStubGhosttyTab *tab = [[PBStubGhosttyTab alloc] init];
	tab.focusedTerminal = [[PBStubGhosttyTerminal alloc] init];
	window.selectedTab = tab;
	stub.frontWindow = window;
	stub.windowsProvider = ^NSArray * {
		return @[ window ];
	};

	NSError *error = [NSError errorWithDomain:@"net.phere.GitXTests" code:3 userInfo:nil];
	stub.sendKeyHandler = ^(NSString *key, GhosttyInputAction action, NSString *modifiers, id target) {
		[util eventDidFail:NULL withError:error];
	};

	BOOL delivered = [util runGhosttyInput:@"line"
			 inLaunchedWindowOfApplication:(GhosttyApplication *)stub
								 directory:[NSURL fileURLWithPath:@"/tmp/repo"]
								   timeout:0.0
							  pollInterval:0.0];

	XCTAssertFalse(delivered);
}

@end
