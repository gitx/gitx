//
//  PBGitDefaults.m
//  GitX
//
//  Created by Jeff Mesnil on 19/10/08.
//  Copyright 2008 Jeff Mesnil (http://jmesnil.net/). All rights reserved.
//

#import "PBGitDefaults.h"
#import "PBHistorySearchController.h"

#define kDefaultVerticalLineLength 50
#define kCommitMessageViewVerticalLineLength @"PBCommitMessageViewVerticalLineLength"
#define kDefaultVerticalBodyLineLength 72
#define kCommitMessageViewVerticalBodyLineLength @"PBCommitMessageViewVerticalBodyLineLength"
#define kCommitMessageViewHasVerticalLine @"PBCommitMessageViewHasVerticalLine"
#define kEnableGist @"PBEnableGist"
#define kEnableGravatar @"PBEnableGravatar"
#define kConfirmPublicGists @"PBConfirmPublicGists"
#define kPublicGist @"PBGistPublic"
#define kShowWhitespaceDifferences @"PBShowWhitespaceDifferences"
#define kOpenCurDirOnLaunch @"PBOpenCurDirOnLaunch"
#define kShowOpenPanelOnLaunch @"PBShowOpenPanelOnLaunch"
#define kShouldCheckoutBranch @"PBShouldCheckoutBranch"
#define kRecentCloneDestination @"PBRecentCloneDestination"
#define kShowStageView @"PBShowStageView"
#define kOpenPreviousDocumentsOnLaunch @"PBOpenPreviousDocumentsOnLaunch"
#define kPreviousDocumentPaths @"PBPreviousDocumentPaths"
#define kBranchFilterState @"PBBranchFilter"
#define kHistorySearchMode @"PBHistorySearchMode"
#define kSuppressedDialogWarnings @"Suppressed Dialog Warnings"
#define kUseRepositoryWatcher @"PBUseRepositoryWatcher"
#define kPruneOnFetch @"PBPruneOnFetch"
#define kTerminalHandler @"PBTerminalHandler"
#define kTerminalOpenAsTab @"PBTerminalOpenAsTab"
#define kAppearance @"PBAppearance"
#define kCommitDateFormat @"PBCommitDateFormat"
#define kCommitDateCustomFormat @"PBCommitDateCustomFormat"
#define kDefaultCommitDateCustomFormat @"yyyy-MM-dd HH:mm"
#define kAppLanguage @"PBAppLanguage"

@implementation PBDialogWarning

- (instancetype)initWithIdentifier:(NSString *)identifier title:(NSString *)title detail:(NSString *)detail
{
	if ((self = [super init])) {
		_identifier = [identifier copy];
		_title = [title copy];
		_detail = [detail copy];
	}
	return self;
}

@end

@implementation PBGitDefaults

+ (void)initialize
{
	NSMutableDictionary *defaultValues = [NSMutableDictionary dictionary];
	[defaultValues setObject:[NSNumber numberWithInt:kDefaultVerticalLineLength]
					  forKey:kCommitMessageViewVerticalLineLength];
	[defaultValues setObject:[NSNumber numberWithInt:kDefaultVerticalBodyLineLength]
					  forKey:kCommitMessageViewVerticalBodyLineLength];
	[defaultValues setObject:[NSNumber numberWithBool:YES]
					  forKey:kCommitMessageViewHasVerticalLine];
	[defaultValues setObject:[NSNumber numberWithBool:YES]
					  forKey:kEnableGist];
	[defaultValues setObject:[NSNumber numberWithBool:YES]
					  forKey:kEnableGravatar];
	[defaultValues setObject:[NSNumber numberWithBool:YES]
					  forKey:kConfirmPublicGists];
	[defaultValues setObject:[NSNumber numberWithBool:NO]
					  forKey:kPublicGist];
	[defaultValues setObject:[NSNumber numberWithBool:YES]
					  forKey:kShowWhitespaceDifferences];
	[defaultValues setObject:[NSNumber numberWithBool:YES]
					  forKey:kOpenCurDirOnLaunch];
	[defaultValues setObject:[NSNumber numberWithBool:YES]
					  forKey:kShowOpenPanelOnLaunch];
	[defaultValues setObject:[NSNumber numberWithBool:YES]
					  forKey:kShouldCheckoutBranch];
	[defaultValues setObject:[NSNumber numberWithBool:NO]
					  forKey:kOpenPreviousDocumentsOnLaunch];
	[defaultValues setObject:[NSNumber numberWithInteger:PBHistorySearchModeBasic]
					  forKey:kHistorySearchMode];
	[defaultValues setObject:[NSNumber numberWithBool:YES]
					  forKey:kUseRepositoryWatcher];
	[defaultValues setObject:[NSNumber numberWithInteger:PBPruneOnFetchUseGitConfig]
					  forKey:kPruneOnFetch];
	[defaultValues setObject:@"com.apple.Terminal"
					  forKey:kTerminalHandler];
	[defaultValues setObject:[NSNumber numberWithBool:NO]
					  forKey:kTerminalOpenAsTab];
	[defaultValues setObject:[NSNumber numberWithInteger:PBAppearanceSystem]
					  forKey:kAppearance];
	[defaultValues setObject:[NSNumber numberWithInteger:PBCommitDateFormatLong]
					  forKey:kCommitDateFormat];
	[defaultValues setObject:kDefaultCommitDateCustomFormat
					  forKey:kCommitDateCustomFormat];
	[defaultValues setObject:[NSNumber numberWithInteger:PBAppLanguageSettingSystem]
					  forKey:kAppLanguage];
	[[NSUserDefaults standardUserDefaults] registerDefaults:defaultValues];
}

+ (NSInteger)commitMessageViewVerticalLineLength
{
	return [[NSUserDefaults standardUserDefaults] integerForKey:kCommitMessageViewVerticalLineLength];
}

+ (BOOL)commitMessageViewHasVerticalLine
{
	return [[NSUserDefaults standardUserDefaults] boolForKey:kCommitMessageViewHasVerticalLine];
}

+ (NSInteger)commitMessageViewVerticalBodyLineLength
{
	return [[NSUserDefaults standardUserDefaults] integerForKey:kCommitMessageViewVerticalBodyLineLength];
}

+ (BOOL)isGistEnabled
{
	return [[NSUserDefaults standardUserDefaults] boolForKey:kEnableGist];
}

+ (BOOL)isGravatarEnabled
{
	return [[NSUserDefaults standardUserDefaults] boolForKey:kEnableGravatar];
}

+ (BOOL)confirmPublicGists
{
	return [[NSUserDefaults standardUserDefaults] boolForKey:kConfirmPublicGists];
}

+ (BOOL)isGistPublic
{
	return [[NSUserDefaults standardUserDefaults] boolForKey:kPublicGist];
}

+ (BOOL)showWhitespaceDifferences
{
	return [[NSUserDefaults standardUserDefaults] boolForKey:kShowWhitespaceDifferences];
}

+ (BOOL)openCurDirOnLaunch
{
	return [[NSUserDefaults standardUserDefaults] boolForKey:kOpenCurDirOnLaunch];
}

+ (BOOL)showOpenPanelOnLaunch
{
	return [[NSUserDefaults standardUserDefaults] boolForKey:kShowOpenPanelOnLaunch];
}

+ (BOOL)shouldCheckoutBranch
{
	return [[NSUserDefaults standardUserDefaults] boolForKey:kShouldCheckoutBranch];
}

+ (void)setShouldCheckoutBranch:(BOOL)shouldCheckout
{
	[[NSUserDefaults standardUserDefaults] setBool:shouldCheckout forKey:kShouldCheckoutBranch];
}

+ (NSString *)recentCloneDestination
{
	return [[NSUserDefaults standardUserDefaults] stringForKey:kRecentCloneDestination];
}

+ (void)setRecentCloneDestination:(NSString *)path
{
	[[NSUserDefaults standardUserDefaults] setObject:path forKey:kRecentCloneDestination];
}

+ (BOOL)showStageView
{
	return [[NSUserDefaults standardUserDefaults] boolForKey:kShowStageView];
}

+ (void)setShowStageView:(BOOL)suppress
{
	return [[NSUserDefaults standardUserDefaults] setBool:suppress forKey:kShowStageView];
}

+ (BOOL)openPreviousDocumentsOnLaunch
{
	return [[NSUserDefaults standardUserDefaults] boolForKey:kOpenPreviousDocumentsOnLaunch];
}

+ (void)setPreviousDocumentPaths:(NSArray *)documentPaths
{
	[[NSUserDefaults standardUserDefaults] setObject:documentPaths forKey:kPreviousDocumentPaths];
}

+ (NSArray *)previousDocumentPaths
{
	return [[NSUserDefaults standardUserDefaults] arrayForKey:kPreviousDocumentPaths];
}

+ (void)removePreviousDocumentPaths
{
	[[NSUserDefaults standardUserDefaults] removeObjectForKey:kPreviousDocumentPaths];
}
+ (NSInteger)branchFilter
{
	return [[NSUserDefaults standardUserDefaults] integerForKey:kBranchFilterState];
}

+ (void)setBranchFilter:(NSInteger)state
{
	[[NSUserDefaults standardUserDefaults] setInteger:state forKey:kBranchFilterState];
}

+ (NSInteger)historySearchMode
{
	return [[NSUserDefaults standardUserDefaults] integerForKey:kHistorySearchMode];
}

+ (void)setHistorySearchMode:(NSInteger)mode
{
	[[NSUserDefaults standardUserDefaults] setInteger:mode forKey:kHistorySearchMode];
}


static NSUserDefaults *userDefaultsOverride;

+ (NSUserDefaults *)userDefaults
{
	return userDefaultsOverride ?: [NSUserDefaults standardUserDefaults];
}

+ (void)useUserDefaults:(NSUserDefaults *)defaults
{
	userDefaultsOverride = defaults;
}

// Suppressed Dialog Warnings
//
// Represents dialogs where the user has checked the "Do not show this message again" checkbox.
// Keep these together in an array to make it easier to reset all the warnings.

+ (NSSet *)suppressedDialogWarnings
{
	NSSet *suppressedDialogWarnings = [NSSet setWithArray:[[self userDefaults] arrayForKey:kSuppressedDialogWarnings]];
	if (suppressedDialogWarnings == nil)
		suppressedDialogWarnings = [NSSet set];

	return suppressedDialogWarnings;
}

+ (NSArray<PBDialogWarning *> *)dialogWarnings
{
	static NSArray<PBDialogWarning *> *warnings;
	static dispatch_once_t once;
	dispatch_once(&once, ^{
		warnings = @[
			[[PBDialogWarning alloc] initWithIdentifier:kDialogConfirmPush
												  title:NSLocalizedString(@"Push a branch", @"Dialog warnings: title")
												 detail:NSLocalizedString(@"Shows the branch and remote before a push starts.", @"Dialog warnings: description")],
			[[PBDialogWarning alloc] initWithIdentifier:kDialogDeleteRef
												  title:NSLocalizedString(@"Delete a branch or tag", @"Dialog warnings: title")
												 detail:NSLocalizedString(@"Deleting a remote branch always asks.", @"Dialog warnings: description")],
			[[PBDialogWarning alloc] initWithIdentifier:kDialogForcePushWithLease
												  title:NSLocalizedString(@"Force push a rejected push", @"Dialog warnings: title")
												 detail:NSLocalizedString(@"Replaces remote commits, unless someone pushed since.", @"Dialog warnings: description")],
			[[PBDialogWarning alloc] initWithIdentifier:kDialogStashDrop
												  title:NSLocalizedString(@"Drop a stash", @"Dialog warnings: title")
												 detail:NSLocalizedString(@"The changes in a dropped stash are hard to recover.", @"Dialog warnings: description")],
			[[PBDialogWarning alloc] initWithIdentifier:kDialogAcceptDroppedRef
												  title:NSLocalizedString(@"Move a branch by dragging it onto a commit", @"Dialog warnings: title")
												 detail:NSLocalizedString(@"Applies to branches and tags dropped in the history list.", @"Dialog warnings: description")],
		];
	});
	return warnings;
}

+ (void)suppressDialogWarningForDialog:(NSString *)dialog
{
	NSSet *suppressedDialogWarnings = [[self suppressedDialogWarnings] setByAddingObject:dialog];

	[[self userDefaults] setObject:[suppressedDialogWarnings allObjects] forKey:kSuppressedDialogWarnings];
}

+ (void)unsuppressDialogWarningForDialog:(NSString *)dialog
{
	NSMutableSet *suppressedDialogWarnings = [[self suppressedDialogWarnings] mutableCopy];
	[suppressedDialogWarnings removeObject:dialog];

	[[self userDefaults] setObject:[suppressedDialogWarnings allObjects] forKey:kSuppressedDialogWarnings];
}

+ (BOOL)isDialogWarningSuppressedForDialog:(NSString *)dialog
{
	return [[self suppressedDialogWarnings] containsObject:dialog];
}

+ (void)resetAllDialogWarnings
{
	[[self userDefaults] setObject:nil forKey:kSuppressedDialogWarnings];
	[[self userDefaults] synchronize];
}


+ (BOOL)useRepositoryWatcher
{
	return [[NSUserDefaults standardUserDefaults] boolForKey:kUseRepositoryWatcher];
}

+ (PBPruneOnFetchSetting)pruneOnFetch
{
	return [[NSUserDefaults standardUserDefaults] integerForKey:kPruneOnFetch];
}

+ (NSString *)terminalHandler
{
	return [[NSUserDefaults standardUserDefaults] stringForKey:kTerminalHandler];
}

+ (void)setTerminalHandler:(NSString *)bundleIdentifier
{
	[[NSUserDefaults standardUserDefaults] setObject:bundleIdentifier forKey:kTerminalHandler];
}

+ (BOOL)terminalOpenAsTab
{
	return [[NSUserDefaults standardUserDefaults] boolForKey:kTerminalOpenAsTab];
}

+ (void)setTerminalOpenAsTab:(BOOL)openAsTab
{
	[[NSUserDefaults standardUserDefaults] setBool:openAsTab forKey:kTerminalOpenAsTab];
}

+ (PBAppearanceSetting)appearance
{
	return [[NSUserDefaults standardUserDefaults] integerForKey:kAppearance];
}

+ (void)setAppearance:(PBAppearanceSetting)appearance
{
	[[NSUserDefaults standardUserDefaults] setInteger:appearance forKey:kAppearance];
}

+ (PBCommitDateFormatSetting)commitDateFormat
{
	return [[NSUserDefaults standardUserDefaults] integerForKey:kCommitDateFormat];
}

+ (NSString *)commitDateCustomFormat
{
	return [[NSUserDefaults standardUserDefaults] stringForKey:kCommitDateCustomFormat];
}

+ (PBAppLanguageSetting)appLanguage
{
	return [[self userDefaults] integerForKey:kAppLanguage];
}

+ (void)setAppLanguage:(PBAppLanguageSetting)language
{
	[[self userDefaults] setInteger:language forKey:kAppLanguage];

	// System Default follows the system language and any per-app language
	// chosen in System Settings, which uses the same AppleLanguages key. Only
	// clear the override when the user explicitly selects System Default here.
	if (language == PBAppLanguageSettingSystem)
		[[self userDefaults] removeObjectForKey:@"AppleLanguages"];
}

// The AppleLanguages value for a setting, or nil when the app follows the
// system language. Values not offered by the popup fall back to the system.
+ (NSString *)languageCodeForAppLanguage:(PBAppLanguageSetting)language
{
	switch (language) {
		case PBAppLanguageSettingEnglish:
			return @"en";
		case PBAppLanguageSettingSimplifiedChinese:
			return @"zh-Hans";
		default:
			return nil;
	}
}

// Called before NSApplicationMain so the bundle picks the localized nibs and
// strings for the chosen language. System Default leaves AppleLanguages alone
// because macOS stores a per-app language choice under that same key; the
// override is cleared in -setAppLanguage: when the user picks System Default.
+ (void)applyAppLanguage
{
	[self applyAppLanguageToUserDefaults:[self userDefaults]];
}

+ (void)applyAppLanguageToUserDefaults:(NSUserDefaults *)defaults
{
	PBAppLanguageSetting language = [defaults integerForKey:kAppLanguage];
	NSString *code = [self languageCodeForAppLanguage:language];
	if (code)
		[defaults setObject:@[ code ] forKey:@"AppleLanguages"];
}

@end
