//
//  PBPrefsWindowController.m
//  GitX
//
//  Created by Christian Jacobsen on 02/10/2008.
//  Copyright 2008 __MyCompanyName__. All rights reserved.
//

#import "PBPrefsWindowController.h"
#import "PBGitRepository.h"
#import "PBGitRepositoryDocument.h"
#import "PBGitWindowController.h"
#import "PBGitCommitController.h"
#import "PBGitDefaults.h"
#import "PBTerminalUtil.h"
#import "PBGitCommitDateFormatter.h"

#define kPreferenceViewIdentifier @"PBGitXPreferenceViewIdentifier"

// A cell-based table steps through its focusable cells on Tab, which parks focus on the checkbox
// column after the table itself. Tab should instead leave the list.
@interface PBDialogWarningsTable : NSTableView
@end

@implementation PBDialogWarningsTable

- (void)keyDown:(NSEvent *)event
{
	NSString *key = event.charactersIgnoringModifiers;
	if ([key isEqualToString:@"\t"])
		[self.window selectNextKeyView:self];
	else if ([key isEqualToString:@"\x19"])
		[self.window selectPreviousKeyView:self];
	else
		[super keyDown:event];
}

@end

@implementation PBPrefsWindowController

#pragma mark DBPrefsWindowController overrides

- (void)windowDidLoad
{
	[super windowDidLoad];

	[self populateLanguages];
	[self populateTerminalHandlers];
	[self updateCommitDateSample];

	dialogWarningsTable.style = NSTableViewStyleFullWidth;
	dialogWarningsTable.enclosingScrollView.verticalScroller.refusesFirstResponder = YES;

	[[NSNotificationCenter defaultCenter] addObserver:self
											 selector:@selector(dialogWarningsDidChange:)
												 name:NSUserDefaultsDidChangeNotification
											   object:nil];
}

- (void)dealloc
{
	[[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)setupToolbar
{
	// GENERAL
	[self addView:generalPrefsView label:@"General" image:[NSImage imageNamed:NSImageNameApplicationIcon]];
	// INTERGRATION
	[self addView:integrationPrefsView label:@"Integration" image:[NSImage imageNamed:NSImageNameNetwork]];
	// CONFIRMATIONS
	[self addView:confirmationsPrefsView label:@"Warnings" image:[NSImage imageNamed:NSImageNameCaution]];
	// UPDATES
	[self addView:updatesPrefsView label:@"Updates"];
}

- (void)displayViewForIdentifier:(NSString *)identifier animate:(BOOL)animate
{
	[super displayViewForIdentifier:identifier animate:animate];

	[[PBGitDefaults userDefaults] setObject:identifier forKey:kPreferenceViewIdentifier];
}

- (NSString *)defaultViewIdentifier
{
	NSString *identifier = [[PBGitDefaults userDefaults] objectForKey:kPreferenceViewIdentifier];
	if (identifier && [toolbarIdentifiers containsObject:identifier])
		return identifier;

	NSLog(@"Ignoring the remembered preferences tab '%@', which this build does not have", identifier);
	return [super defaultViewIdentifier];
}

#pragma mark -
#pragma mark Delegate methods

- (IBAction)checkGitValidity:sender
{
	// FIXME: This does not work reliably, probably due to: http://www.cocoabuilder.com/archive/message/cocoa/2008/9/10/217850
	//[badGitPathIcon setHidden:[PBGitRepository validateGit:[[NSValueTransformer valueTransformerForName:@"PBNSURLPathUserDefaultsTransfomer"] reverseTransformedValue:[gitPathController URL]]]];
}

- (IBAction)resetGitPath:sender
{
	[[NSUserDefaults standardUserDefaults] removeObjectForKey:@"gitExecutable"];
}

- (void)pathCell:(NSPathCell *)pathCell willDisplayOpenPanel:(NSOpenPanel *)openPanel
{
	[openPanel setCanChooseDirectories:NO];
	[openPanel setCanChooseFiles:YES];
	[openPanel setAllowsMultipleSelection:NO];
	[openPanel setTreatsFilePackagesAsDirectories:YES];
	[openPanel setAccessoryView:gitPathOpenAccessory];
	[openPanel setResolvesAliases:NO];
	//[[openPanel _navView] setShowsHiddenFiles:YES];

	gitPathOpenPanel = openPanel;
}

- (IBAction)resetAllDialogWarnings:(id)sender
{
	[PBGitDefaults resetAllDialogWarnings];
	[dialogWarningsTable reloadData];
}

#pragma mark -
#pragma mark Dialog warnings

- (void)dialogWarningsDidChange:(NSNotification *)notification
{
	[dialogWarningsTable reloadData];
}

- (NSInteger)numberOfRowsInTableView:(NSTableView *)tableView
{
	return [PBGitDefaults dialogWarnings].count;
}

- (id)tableView:(NSTableView *)tableView objectValueForTableColumn:(NSTableColumn *)column row:(NSInteger)row
{
	PBDialogWarning *warning = [PBGitDefaults dialogWarnings][row];

	if ([column.identifier isEqualToString:@"skip"])
		return @([PBGitDefaults isDialogWarningSuppressedForDialog:warning.identifier]);

	NSMutableAttributedString *text = [[NSMutableAttributedString alloc] initWithString:warning.title
																			 attributes:@{NSFontAttributeName : [NSFont systemFontOfSize:NSFont.systemFontSize]}];
	[text appendAttributedString:[[NSAttributedString alloc] initWithString:[@"\n" stringByAppendingString:warning.detail]
																 attributes:@{
																	 NSFontAttributeName : [NSFont systemFontOfSize:NSFont.smallSystemFontSize],
																	 NSForegroundColorAttributeName : NSColor.secondaryLabelColor,
																 }]];
	return text;
}

- (void)tableView:(NSTableView *)tableView setObjectValue:(id)value forTableColumn:(NSTableColumn *)column row:(NSInteger)row
{
	if (![column.identifier isEqualToString:@"skip"])
		return;

	NSString *identifier = [PBGitDefaults dialogWarnings][row].identifier;
	if ([value boolValue])
		[PBGitDefaults suppressDialogWarningForDialog:identifier];
	else
		[PBGitDefaults unsuppressDialogWarningForDialog:identifier];
}

#pragma mark -
#pragma mark Language

- (void)populateLanguages
{
	languageLabel.stringValue = NSLocalizedString(@"Language:", @"Preferences: label for the language popup");
	languagePopup.menu.autoenablesItems = NO;
	[languagePopup removeAllItems];

	NSArray<NSNumber *> *languages = @[
		@(PBAppLanguageSettingSystem),
		@(PBAppLanguageSettingEnglish),
		@(PBAppLanguageSettingSimplifiedChinese),
	];

	for (NSNumber *languageNumber in languages) {
		PBAppLanguageSetting language = languageNumber.integerValue;
		NSString *title;
		switch (language) {
			case PBAppLanguageSettingSystem:
				title = NSLocalizedString(@"System Default", @"Preferences: language follows the system");
				break;
			case PBAppLanguageSettingEnglish:
				title = @"English";
				break;
			case PBAppLanguageSettingSimplifiedChinese:
				title = @"简体中文";
				break;
			default:
				continue;
		}

		NSMenuItem *item = [[NSMenuItem alloc] initWithTitle:title
													  action:NULL
											   keyEquivalent:@""];
		item.tag = language;
		[languagePopup.menu addItem:item];
	}

	[languagePopup selectItemWithTag:[PBGitDefaults appLanguage]];
	if (!languagePopup.selectedItem)
		[languagePopup selectItemWithTag:PBAppLanguageSettingSystem];
}

- (IBAction)changeLanguage:(id)sender
{
	PBAppLanguageSetting language = [sender selectedTag];
	if (language == [PBGitDefaults appLanguage]) {
		return;
	}

	[PBGitDefaults setAppLanguage:language];

	NSAlert *alert = [[NSAlert alloc] init];
	alert.messageText = NSLocalizedString(@"Restart GitX to Change the Language", @"Preferences: alert title after changing the language");
	alert.informativeText = NSLocalizedString(@"The new language will be used the next time GitX opens.", @"Preferences: alert message after changing the language");
	[alert addButtonWithTitle:NSLocalizedString(@"Restart Now", @"Preferences: relaunch button after changing the language")];
	NSButton *laterButton = [alert addButtonWithTitle:NSLocalizedString(@"Later", @"Preferences: button to apply the language change after a later launch")];
	laterButton.keyEquivalent = @"\e";

	if ([self runAlert:alert] != NSAlertFirstButtonReturn) {
		return;
	}

	if ([self hasUnfinishedCommitMessageDrafts]) {
		NSAlert *draftAlert = [[NSAlert alloc] init];
		draftAlert.alertStyle = NSAlertStyleWarning;
		draftAlert.messageText = NSLocalizedString(@"Unfinished Commit Messages", @"Preferences: alert title warning that restarting discards commit messages");
		draftAlert.informativeText = NSLocalizedString(@"Restarting GitX will discard any commit messages you have not committed yet.", @"Preferences: alert message warning that restarting discards unfinished commit messages");
		[draftAlert addButtonWithTitle:NSLocalizedString(@"Restart and Discard", @"Preferences: button to restart and discard unfinished commit messages")];
		NSButton *cancelButton = [draftAlert addButtonWithTitle:NSLocalizedString(@"Cancel", @"Preferences: button to cancel restarting to keep unfinished commit messages")];
		cancelButton.keyEquivalent = @"\e";

		if ([self runAlert:draftAlert] != NSAlertFirstButtonReturn) {
			return;
		}
	}

	[self restartApplication];
}

- (NSModalResponse)runAlert:(NSAlert *)alert
{
	return [alert runModal];
}

- (BOOL)hasUnfinishedCommitMessageDrafts
{
	for (NSDocument *document in [[NSDocumentController sharedDocumentController] documents]) {
		if (![document isKindOfClass:[PBGitRepositoryDocument class]]) {
			continue;
		}

		PBGitWindowController *windowController = [(PBGitRepositoryDocument *)document windowController];
		if ([windowController.commitViewController hasUnfinishedCommitMessageDraft]) {
			return YES;
		}
	}
	return NO;
}

- (void)restartApplication
{
	[self launchNewApplicationInstanceWithCompletionHandler:^(NSError *error) {
		if (error) {
			NSAlert *alert = [[NSAlert alloc] init];
			alert.messageText = NSLocalizedString(@"Could Not Restart GitX", @"Preferences: alert title when relaunching for a language change fails");
			alert.informativeText = [NSString stringWithFormat:NSLocalizedString(@"The language was saved, but GitX could not be restarted: %@", @"Preferences: alert message when relaunching for a language change fails, with the error description"), error.localizedDescription];
			[self runAlert:alert];
			return;
		}

		[self terminateApplication];
	}];
}

- (void)launchNewApplicationInstanceWithCompletionHandler:(void (^)(NSError *error))completionHandler
{
	NSWorkspaceOpenConfiguration *configuration = [NSWorkspaceOpenConfiguration configuration];
	configuration.createsNewApplicationInstance = YES;

	NSURL *bundleURL = [[NSBundle mainBundle] bundleURL];
	[[NSWorkspace sharedWorkspace] openApplicationAtURL:bundleURL
										  configuration:configuration
									  completionHandler:^(NSRunningApplication *application, NSError *error) {
										  dispatch_async(dispatch_get_main_queue(), ^{
											  completionHandler(error);
										  });
									  }];
}

- (void)terminateApplication
{
	[NSApp terminate:nil];
}

#pragma mark -
#pragma mark Terminal application

- (void)populateTerminalHandlers
{
	terminalHandlerPopup.menu.autoenablesItems = NO;
	[terminalHandlerPopup removeAllItems];

	for (NSString *handler in [PBTerminalUtil supportedHandlers]) {
		NSMenuItem *item = [[NSMenuItem alloc] initWithTitle:[PBTerminalUtil nameForHandler:handler]
													  action:NULL
											   keyEquivalent:@""];
		item.representedObject = handler;

		if (![PBTerminalUtil isHandlerInstalled:handler]) {
			item.enabled = NO;
			item.toolTip = [NSString stringWithFormat:@"%@ is not installed", item.title];
		}

		[terminalHandlerPopup.menu addItem:item];
	}

	NSString *handler = [PBTerminalUtil handlerForPreference:[PBGitDefaults terminalHandler]];
	NSInteger index = [terminalHandlerPopup indexOfItemWithRepresentedObject:handler];
	if (index != -1) {
		[terminalHandlerPopup selectItemAtIndex:index];
	}

	[self updateTerminalOpenAsTab];
}

// Only iTerm2 can be told to open a tab, so the checkbox is offered for it
// alone rather than being left on and doing nothing.
- (void)updateTerminalOpenAsTab
{
	NSString *handler = [[terminalHandlerPopup selectedItem] representedObject];

	terminalOpenAsTabCheckbox.enabled = [PBTerminalUtil handlerSupportsTabs:handler];
	terminalOpenAsTabCheckbox.state = [PBGitDefaults terminalOpenAsTab] ? NSControlStateValueOn : NSControlStateValueOff;
}

- (IBAction)changeTerminalHandler:(id)sender
{
	NSString *handler = [[sender selectedItem] representedObject];
	if (!handler) {
		return;
	}

	[PBGitDefaults setTerminalHandler:handler];

	[self updateTerminalOpenAsTab];
}

- (IBAction)changeTerminalOpenAsTab:(id)sender
{
	[PBGitDefaults setTerminalOpenAsTab:([sender state] == NSControlStateValueOn)];
}

#pragma mark -
#pragma mark Commit date format

// UI-test hook: GITX_UITEST_NOW, in seconds since 1970, replaces the current
// time in the sample so that screenshots of this pane do not change every minute.
- (NSDate *)commitDateSampleDate
{
	NSString *uitestNow = [[[NSProcessInfo processInfo] environment] objectForKey:@"GITX_UITEST_NOW"];
	if (uitestNow.length == 0)
		return [NSDate date];

	NSLog(@"[UITest] Showing the commit date sample for GITX_UITEST_NOW=%@", uitestNow);
	return [NSDate dateWithTimeIntervalSince1970:uitestNow.doubleValue];
}

// The popup and the field are read rather than the preferences they write, so
// the sample shows what was just picked whichever of them the change came from.
- (void)updateCommitDateSample
{
	PBCommitDateFormatSetting setting = commitDateFormatPopup.selectedTag;
	NSString *customFormat = commitDateCustomFormatField.stringValue;

	commitDateCustomFormatField.enabled = (setting == PBCommitDateFormatCustom);

	NSDateFormatter *formatter = [PBGitCommitDateFormatter dateFormatterForSetting:setting customFormat:customFormat];
	NSString *sample = [formatter stringFromDate:[self commitDateSampleDate]];

	// A pattern can be well formed and still render to nothing, so the sample
	// says the column would be empty instead of going blank itself.
	commitDateSampleField.stringValue = sample.length ? sample : NSLocalizedString(@"(nothing)", @"Preferences: what an empty commit date pattern shows");
}

- (IBAction)changeCommitDateFormat:(id)sender
{
	[self updateCommitDateSample];
}

- (void)controlTextDidChange:(NSNotification *)notification
{
	if (notification.object == commitDateCustomFormatField)
		[self updateCommitDateSample];
}

#pragma mark -
#pragma mark Git Path open panel actions

- (IBAction)showHideAllFiles:sender
{
	/* FIXME: This uses undocumented OpenPanel features to show hidden files! */
	NSNumber *showHidden = [NSNumber numberWithBool:[sender state] == NSControlStateValueOn];
	[[gitPathOpenPanel valueForKey:@"_navView"] setValue:showHidden forKey:@"showsHiddenFiles"];
}

@end
