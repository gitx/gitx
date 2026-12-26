//
//  PBPrefsWindowController.m
//  GitX
//
//  Created by Christian Jacobsen on 02/10/2008.
//  Copyright 2008 __MyCompanyName__. All rights reserved.
//

#import "PBPrefsWindowController.h"
#import "PBGitRepository.h"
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

	[self populateTerminalHandlers];
	languageLabel.stringValue = NSLocalizedString(@"Language:", @"Preferences: label for the Language & Region button");
	languageAndRegionButton.title = NSLocalizedString(@"Language & Region…", @"Preferences: button that opens the Language & Region system settings");
	languageAndRegionButton.toolTip = NSLocalizedString(@"Opens the Language & Region page in System Settings.", @"Preferences: tooltip for the Language & Region button");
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

- (IBAction)showLanguageAndRegion:(id)sender
{
	NSURL *url = [NSURL URLWithString:@"x-apple.systempreferences:com.apple.Localization-Settings.extension"];
	if (![[NSWorkspace sharedWorkspace] openURL:url])
		NSLog(@"Could not open System Settings > Language & Region");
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

		if (![PBTerminalUtil isHandlerUsable:handler]) {
			item.enabled = NO;
			item.toolTip = [PBTerminalUtil unavailableReasonForHandler:handler];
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

// Only handlers with a tab command can be told to open a tab, so the checkbox
// is offered for them alone rather than being left on and doing nothing.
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
