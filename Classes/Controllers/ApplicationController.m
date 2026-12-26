//
//  GitTest_AppDelegate.m
//  GitTest
//
//  Created by Pieter de Bie on 13-06-08.
//  Copyright __MyCompanyName__ 2008 . All rights reserved.
//

#import "ApplicationController.h"
#import "PBRepositoryDocumentController.h"
#import "PBGitRevisionCell.h"
#import "PBGitWindowController.h"
#import "PBServicesController.h"
#import "PBGitXProtocol.h"
#import "PBPrefsWindowController.h"
#import "PBNSURLPathUserDefaultsTransfomer.h"
#import "PBGitDefaults.h"
#import "PBCloneRepositoryPanel.h"
#import "OpenRecentController.h"
#import "PBGitBinary.h"

#import <Sparkle/SPUStandardUpdaterController.h>
#import <Sparkle/SPUUpdater.h>
#import <Sparkle/SPUUpdaterDelegate.h>

static OpenRecentController *recentsDialog = nil;

@interface ApplicationController () <SPUUpdaterDelegate>
@property (nonatomic, strong) SPUStandardUpdaterController *updaterController;
@end

@implementation ApplicationController

- (ApplicationController *)init
{
#ifdef DEBUG_BUILD
	[NSApp activateIgnoringOtherApps:YES];
#endif

	if (!(self = [super init]))
		return nil;

	if (![[NSBundle bundleWithPath:@"/System/Library/Frameworks/Quartz.framework/Frameworks/QuickLookUI.framework"] load])
		if (![[NSBundle bundleWithPath:@"/System/Library/PrivateFrameworks/QuickLookUI.framework"] load])
			NSLog(@"Could not load QuickLook");

	/* Value Transformers */
	NSValueTransformer *transformer = [[PBNSURLPathUserDefaultsTransfomer alloc] init];
	[NSValueTransformer setValueTransformer:transformer forName:@"PBNSURLPathUserDefaultsTransfomer"];

	// Make sure the PBGitDefaults is initialized, by calling a random method
	[PBGitDefaults class];

	started = NO;
	return self;
}

- (void)registerServices
{
	// Register URL
	[NSURLProtocol registerClass:[PBGitXProtocol class]];

	// Register the service class
	PBServicesController *services = [[PBServicesController alloc] init];
	[NSApp setServicesProvider:services];

	// Force update the services menu if we have a new services version
	NSInteger serviceVersion = [[NSUserDefaults standardUserDefaults] integerForKey:@"Services Version"];
	if (serviceVersion < 2) {
		NSLog(@"Updating services menu…");
		NSUpdateDynamicServices();
		[[NSUserDefaults standardUserDefaults] setInteger:2 forKey:@"Services Version"];
	}
}

- (void)application:(NSApplication *)sender openFiles:(NSArray<NSString *> *)filenames
{
	PBRepositoryDocumentController *controller = [PBRepositoryDocumentController sharedDocumentController];

	for (NSString *filename in filenames) {
		NSURL *repository = [NSURL fileURLWithPath:filename];
		[controller openDocumentWithContentsOfURL:repository
										  display:YES
								completionHandler:^void(NSDocument *document, BOOL documentWasAlreadyOpen, NSError *error) {
									if (!document) {
										NSLog(@"Error opening repository \"%@\": %@", repository.path, error);
										[controller presentError:error];
										[sender replyToOpenOrPrint:NSApplicationDelegateReplyFailure];
									} else {
										[sender replyToOpenOrPrint:NSApplicationDelegateReplySuccess];
									}
								}];
	}
}

- (BOOL)applicationShouldOpenUntitledFile:(NSApplication *)sender
{
	if (!started || [[[NSDocumentController sharedDocumentController] documents] count])
		return NO;
	// Suppress the recents dialog during UI tests so the test-repo window
	// opens cleanly without a competing sheet/panel.
	if ([[[NSProcessInfo processInfo] environment] objectForKey:@"GITX_UITEST_REPO"] ||
		[[[NSProcessInfo processInfo] environment] objectForKey:@"GITX_SCREENSHOT_REPO"])
		return NO;
	return YES;
}

- (BOOL)applicationOpenUntitledFile:(NSApplication *)theApplication
{
	recentsDialog = [[OpenRecentController alloc] init];
	if ([recentsDialog.possibleResults count] > 0) {
		[recentsDialog show];
		return YES;
	} else {
		return NO;
	}
}

- (void)applicationWillFinishLaunching:(NSNotification *)notification
{
	[self applyAppearancePreference];

	[[NSNotificationCenter defaultCenter] addObserver:self
											 selector:@selector(userDefaultsDidChange:)
												 name:NSUserDefaultsDidChangeNotification
											   object:nil];
}

- (void)userDefaultsDidChange:(NSNotification *)notification
{
	[self applyAppearancePreference];
}

- (void)applyAppearancePreference
{
	NSAppearance *appearance = nil;

	switch ([PBGitDefaults appearance]) {
		case PBAppearanceLight:
			appearance = [NSAppearance appearanceNamed:NSAppearanceNameAqua];
			break;
		case PBAppearanceDark:
			appearance = [NSAppearance appearanceNamed:NSAppearanceNameDarkAqua];
			break;
		case PBAppearanceSystem:
			break;
	}

	if (NSApp.appearance == appearance || [NSApp.appearance.name isEqualToString:appearance.name])
		return;

	NSLog(@"Applying appearance preference: %@", appearance.name ?: @"system");
	NSApp.appearance = appearance;
}

- (IBAction)changeAppearance:(id)sender
{
	[PBGitDefaults setAppearance:[sender tag]];
}

- (BOOL)validateMenuItem:(NSMenuItem *)menuItem
{
	if (menuItem.action == @selector(changeAppearance:))
		menuItem.state = (menuItem.tag == [PBGitDefaults appearance]) ? NSControlStateValueOn : NSControlStateValueOff;

	if (menuItem.action == @selector(installCliTool:))
		menuItem.state = [self isCliToolInstalled] ? NSControlStateValueOn : NSControlStateValueOff;

	return YES;
}

- (void)applicationDidFinishLaunching:(NSNotification *)notification
{
#if !DEBUG
	// Only enable Sparkle updates in Release builds
	// In Debug builds, skip updater to avoid EdDSA key validation errors
	NSLog(@"DEBUG: Initializing Sparkle updater (Release build)");
	self.updaterController = [[SPUStandardUpdaterController alloc] initWithUpdaterDelegate:self userDriverDelegate:nil];
	[self.updaterController.updater setSendsSystemProfile:YES];
#else
	NSLog(@"DEBUG: Skipping Sparkle updater initialization (Debug build)");
#endif

	// Make sure Git's SSH password requests get forwarded to our little UI tool:
	setenv("SSH_ASKPASS", [[[NSBundle mainBundle] pathForResource:@"gitx_askpasswd" ofType:@""] UTF8String], 1);
	setenv("DISPLAY", "localhost:0", 1);

	[NSApp registerObserverForAppearanceChanges:self];
	[self registerServices];
	started = YES;

	// UI-test hook: open a repo path passed via environment variable so that
	// XCUITests always get a document window without relying on recents or
	// Launch Services registration.
	NSDictionary *env = [[NSProcessInfo processInfo] environment];
	NSString *uitestRepo = env[@"GITX_UITEST_REPO"] ?: env[@"GITX_SCREENSHOT_REPO"];
	// Resolve symlinks so the document controller gets the real path
	if (uitestRepo.length > 0) {
		uitestRepo = uitestRepo.stringByResolvingSymlinksInPath;
	}
	// Verify the path actually exists before trying to open it
	if (uitestRepo.length > 0 &&
		![[NSFileManager defaultManager] fileExistsAtPath:uitestRepo]) {
		NSLog(@"[UITest] Repo path does not exist: %@, ignoring", uitestRepo);
		uitestRepo = nil;
	}
	if (uitestRepo.length > 0) {
		NSURL *repoURL = [NSURL fileURLWithPath:uitestRepo];
		PBRepositoryDocumentController *controller = [PBRepositoryDocumentController sharedDocumentController];
		// Defer to the next run-loop iteration so the app is fully initialised.
		dispatch_async(dispatch_get_main_queue(), ^{
			[controller openDocumentWithContentsOfURL:repoURL
											  display:YES
									completionHandler:^(NSDocument *document, BOOL documentWasAlreadyOpen, NSError *error) {
										if (!document) {
											NSLog(@"[UITest] Failed to open repo %@: %@", uitestRepo, error);
											// Fall back to Open Recent so the app has some window
											dispatch_async(dispatch_get_main_queue(), ^{
												[recentsDialog show];
											});
										}
									}];
		});
	}
}

- (void)windowWillClose:sender
{
	[firstResponder terminate:sender];
}

//Override the default behavior
- (IBAction)openDocument:(id)sender
{
	NSOpenPanel *panel = [[NSOpenPanel alloc] init];

	[panel setCanChooseFiles:false];
	[panel setCanChooseDirectories:true];

	[panel beginWithCompletionHandler:^(NSInteger result) {
		if (result == NSModalResponseOK) {
			PBRepositoryDocumentController *controller = [PBRepositoryDocumentController sharedDocumentController];
			[controller openDocumentWithContentsOfURL:panel.URL
											  display:true
									completionHandler:^(NSDocument *_Nullable document, BOOL documentWasAlreadyOpen, NSError *_Nullable error) {
										if (!document) {
											NSLog(@"Error opening repository \"%@\": %@", panel.URL.path, error);
											[controller presentError:error];
										}
									}];
		}
	}];
}

- (IBAction)openPreferencesWindow:(id)sender
{
	[[PBPrefsWindowController sharedPrefsWindowController] showWindow:nil];
}

- (IBAction)showAboutPanel:(id)sender
{
	NSString *gitversion = [[[NSBundle mainBundle] infoDictionary] objectForKey:@"CFBundleGitVersion"];
	NSMutableDictionary *dict = [[NSMutableDictionary alloc] init];
	if (gitversion)
		[dict addEntriesFromDictionary:[[NSDictionary alloc] initWithObjectsAndKeys:gitversion, @"Version", nil]];

#ifdef DEBUG_BUILD
	[dict addEntriesFromDictionary:[[NSDictionary alloc] initWithObjectsAndKeys:@"GitX (DEBUG)", @"ApplicationName", nil]];
#endif

	[dict addEntriesFromDictionary:[[NSDictionary alloc] initWithObjectsAndKeys:@"GitX", @"ApplicationName", nil]];

	[NSApp orderFrontStandardAboutPanelWithOptions:dict];
}

- (IBAction)showCloneRepository:(id)sender
{
	if (!cloneRepositoryPanel)
		cloneRepositoryPanel = [PBCloneRepositoryPanel panel];

	[cloneRepositoryPanel showWindow:self];
}

- (IBAction)installCliTool:(id)sender;
{
	BOOL success = NO;
	NSString *installationPath = @"/usr/local/bin/";
	NSString *installationName = @"gitx";
	NSString *toolPath = [[NSBundle mainBundle] pathForResource:@"gitx" ofType:@""];

	if (toolPath) {
		// Escape paths for shell script
		NSString *escapedToolPath = [toolPath stringByReplacingOccurrencesOfString:@"'" withString:@"'\\''"];
		NSString *escapedInstallPath = [installationPath stringByReplacingOccurrencesOfString:@"'" withString:@"'\\''"];
		NSString *destinationPath = [installationPath stringByAppendingString:installationName];
		NSString *escapedDestinationPath = [destinationPath stringByReplacingOccurrencesOfString:@"'" withString:@"'\\''"];

		// Build shell script with proper error handling
		NSString *script = [NSString stringWithFormat:
			@"do shell script \"mkdir -p '%@' && ln -fs '%@' '%@'\" with administrator privileges",
			escapedInstallPath, escapedToolPath, escapedDestinationPath];

		// Execute AppleScript
		NSAppleScript *appleScript = [[NSAppleScript alloc] initWithSource:script];
		NSDictionary *errorDict = nil;
		NSAppleEventDescriptor *result = [appleScript executeAndReturnError:&errorDict];

		if (result && !errorDict) {
			success = YES;
		} else {
			NSLog(@"Installation failed with error: %@", errorDict);
		}
	}

	NSAlert *alert = [[NSAlert alloc] init];
	if (success) {
		alert.messageText = NSLocalizedString(@"Installation Complete", @"Headline for successfully completed installation of the command line tool");
		alert.informativeText = [NSString stringWithFormat:NSLocalizedString(@"The gitx tool has been installed to \"%@\".", @"Informative text for successfully completed installation of the command line tool at the location %@"), installationPath];
	} else {
		alert.messageText = NSLocalizedString(@"Installation Failed", @"Headline for failed installation of the command line tool");
		alert.informativeText = [NSString stringWithFormat:NSLocalizedString(@"Installation to \"%@\" failed.", @"Informative text for successfully completed installation of the command line tool at the location %@"), installationPath];
	}
	[alert runModal];
}

// The full path the "Enable Terminal Usage…" menu item installs, e.g. /usr/local/bin/gitx.
- (NSString *)cliToolInstalledPath
{
	return @"/usr/local/bin/gitx";
}

// YES when /usr/local/bin/gitx is a symlink pointing at the gitx tool bundled
// inside this app, i.e. -installCliTool: has already been run for this copy
// of GitX. Used to show a checkmark on the menu item rather than re-running
// the installer (and re-prompting for admin credentials) unconditionally.
- (BOOL)isCliToolInstalled
{
	NSString *toolPath = [[NSBundle mainBundle] pathForResource:@"gitx" ofType:@""];
	if (!toolPath)
		return NO;

	NSString *installedPath = [self cliToolInstalledPath];
	NSString *destination = [[NSFileManager defaultManager] destinationOfSymbolicLinkAtPath:installedPath error:nil];
	if (!destination)
		return NO;

	return [destination.stringByStandardizingPath isEqualToString:toolPath.stringByStandardizingPath];
}

#pragma mark Sparkle delegate methods

- (NSArray *)feedParametersForUpdater:(SPUUpdater *)updater sendingSystemProfile:(BOOL)sendingProfile
{
	NSArray *keys = [NSArray arrayWithObjects:@"key", @"displayKey", @"value", @"displayValue", nil];
	NSMutableArray *feedParameters = [NSMutableArray array];

	// only add parameters if the profile is being sent this time
	if (sendingProfile) {
		NSString *CFBundleGitVersion = [[[NSBundle mainBundle] infoDictionary] valueForKey:@"CFBundleGitVersion"];
		if (CFBundleGitVersion)
			[feedParameters addObject:[NSDictionary dictionaryWithObjects:[NSArray arrayWithObjects:@"CFBundleGitVersion", @"Full Version", CFBundleGitVersion, CFBundleGitVersion, nil]
																  forKeys:keys]];

		NSString *gitVersion = [PBGitBinary version];
		if (gitVersion)
			[feedParameters addObject:[NSDictionary dictionaryWithObjects:[NSArray arrayWithObjects:@"gitVersion", @"git Version", gitVersion, gitVersion, nil]
																  forKeys:keys]];
	}

	return feedParameters;
}


#pragma mark Help menu

- (IBAction)showHelp:(id)sender
{
	[[NSWorkspace sharedWorkspace] openURL:[NSURL URLWithString:@"https://gitx.github.io"]];
}

- (IBAction)reportAProblem:(id)sender
{
	[[NSWorkspace sharedWorkspace] openURL:[NSURL URLWithString:@"https://github.com/gitx/gitx/issues"]];
}

- (IBAction)showChangeLog:(id)sender
{
	[[NSWorkspace sharedWorkspace] openURL:[NSURL URLWithString:@"https://github.com/gitx/gitx/releases"]];
}


@end
