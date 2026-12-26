//
//  PBAppLanguagePreferenceTests.m
//  GitXTests
//

#import <XCTest/XCTest.h>
#import "PBGitDefaults.h"
#import "PBPrefsWindowController.h"

@interface PBPrefsWindowController (LanguageTesting)
- (void)populateLanguages;
- (NSModalResponse)runAlert:(NSAlert *)alert;
- (BOOL)hasUnfinishedCommitMessageDrafts;
- (void)launchNewApplicationInstanceWithCompletionHandler:(void (^)(NSError *error))completionHandler;
- (void)terminateApplication;
@end

@interface PBStubPrefsWindowController : PBPrefsWindowController
@property (nonatomic, copy) NSModalResponse (^alertHandler)(NSAlert *alert);
@property (nonatomic, copy) void (^launchHandler)(void (^completion)(NSError *error));
@property (nonatomic, strong) NSMutableArray<NSAlert *> *presentedAlerts;
@property (nonatomic) BOOL unfinishedCommitMessageDrafts;
@property (nonatomic) NSInteger launchCount;
@property (nonatomic) NSInteger terminateCount;
@end

@implementation PBStubPrefsWindowController

- (instancetype)init
{
	if ((self = [super initWithWindow:nil])) {
		_presentedAlerts = [NSMutableArray array];
	}
	return self;
}

- (NSModalResponse)runAlert:(NSAlert *)alert
{
	[self.presentedAlerts addObject:alert];
	return self.alertHandler ? self.alertHandler(alert) : NSAlertFirstButtonReturn;
}

- (BOOL)hasUnfinishedCommitMessageDrafts
{
	return self.unfinishedCommitMessageDrafts;
}

- (void)launchNewApplicationInstanceWithCompletionHandler:(void (^)(NSError *error))completionHandler
{
	self.launchCount++;
	if (self.launchHandler) {
		self.launchHandler(completionHandler);
	} else {
		completionHandler(nil);
	}
}

- (void)terminateApplication
{
	self.terminateCount++;
}

@end

@interface PBAppLanguagePreferenceTests : XCTestCase {
	NSString *suiteName;
	NSUserDefaults *testDefaults;
}
@end

@implementation PBAppLanguagePreferenceTests

- (void)setUp
{
	[super setUp];

	suiteName = @"net.phere.GitXTests.AppLanguage";
	testDefaults = [[NSUserDefaults alloc] initWithSuiteName:suiteName];
	[PBGitDefaults useUserDefaults:testDefaults];
}

- (void)tearDown
{
	[PBGitDefaults useUserDefaults:nil];
	[testDefaults removePersistentDomainForName:suiteName];
	[super tearDown];
}

- (void)testTheDefaultIsToFollowTheSystemLanguage
{
	XCTAssertEqual([PBGitDefaults appLanguage], PBAppLanguageSettingSystem);
	XCTAssertNil([PBGitDefaults languageCodeForAppLanguage:PBAppLanguageSettingSystem]);
}

- (void)testEachOfferedLanguageMapsToItsBundleLocalization
{
	XCTAssertEqualObjects([PBGitDefaults languageCodeForAppLanguage:PBAppLanguageSettingEnglish], @"en");
	XCTAssertEqualObjects([PBGitDefaults languageCodeForAppLanguage:PBAppLanguageSettingSimplifiedChinese], @"zh-Hans");
	XCTAssertNil([PBGitDefaults languageCodeForAppLanguage:(PBAppLanguageSetting)42]);
}

- (void)testTheChosenLanguageIsStored
{
	[PBGitDefaults setAppLanguage:PBAppLanguageSettingSimplifiedChinese];
	XCTAssertEqual([PBGitDefaults appLanguage], PBAppLanguageSettingSimplifiedChinese);

	[PBGitDefaults setAppLanguage:PBAppLanguageSettingEnglish];
	XCTAssertEqual([PBGitDefaults appLanguage], PBAppLanguageSettingEnglish);
}

- (void)testTheChosenLanguageBecomesTheAppsAppleLanguagesOverride
{
	[PBGitDefaults setAppLanguage:PBAppLanguageSettingSimplifiedChinese];
	[PBGitDefaults applyAppLanguageToUserDefaults:testDefaults];
	XCTAssertEqualObjects([testDefaults persistentDomainForName:suiteName][@"AppleLanguages"], (@[ @"zh-Hans" ]));

	[PBGitDefaults setAppLanguage:PBAppLanguageSettingEnglish];
	[PBGitDefaults applyAppLanguageToUserDefaults:testDefaults];
	XCTAssertEqualObjects([testDefaults persistentDomainForName:suiteName][@"AppleLanguages"], (@[ @"en" ]));
}

// macOS stores a per-app language choice under the same AppleLanguages key.
// Launching with System Default selected must not erase that choice.
- (void)testSystemDefaultLaunchLeavesAnExistingAppleLanguagesOverrideAlone
{
	[PBGitDefaults setAppLanguage:PBAppLanguageSettingSystem];
	[testDefaults setObject:@[ @"fr" ] forKey:@"AppleLanguages"];

	[PBGitDefaults applyAppLanguageToUserDefaults:testDefaults];

	XCTAssertEqualObjects([testDefaults persistentDomainForName:suiteName][@"AppleLanguages"], (@[ @"fr" ]));
}

- (void)testSwitchingBackToSystemDefaultClearsTheAppsLanguageOverride
{
	[PBGitDefaults setAppLanguage:PBAppLanguageSettingEnglish];
	[PBGitDefaults applyAppLanguageToUserDefaults:testDefaults];
	XCTAssertEqualObjects([testDefaults persistentDomainForName:suiteName][@"AppleLanguages"], (@[ @"en" ]));

	[PBGitDefaults setAppLanguage:PBAppLanguageSettingSystem];
	XCTAssertNil([testDefaults persistentDomainForName:suiteName][@"AppleLanguages"]);
}

- (void)testChoosingTheCurrentLanguageDoesNothing
{
	PBStubPrefsWindowController *controller = [[PBStubPrefsWindowController alloc] init];
	NSPopUpButton *popup = [self popupSelectingLanguage:PBAppLanguageSettingSystem];

	[controller changeLanguage:popup];

	XCTAssertEqual([PBGitDefaults appLanguage], PBAppLanguageSettingSystem);
	XCTAssertEqual(controller.presentedAlerts.count, 0u);
	XCTAssertEqual(controller.launchCount, 0);
	XCTAssertEqual(controller.terminateCount, 0);
}

- (void)testChoosingLaterSavesTheLanguageWithoutRestarting
{
	PBStubPrefsWindowController *controller = [[PBStubPrefsWindowController alloc] init];
	controller.alertHandler = ^NSModalResponse(NSAlert *alert) {
		return NSAlertSecondButtonReturn;
	};

	[controller changeLanguage:[self popupSelectingLanguage:PBAppLanguageSettingEnglish]];

	XCTAssertEqual([PBGitDefaults appLanguage], PBAppLanguageSettingEnglish);
	XCTAssertEqual(controller.presentedAlerts.count, 1u);
	XCTAssertEqual(controller.launchCount, 0);
	XCTAssertEqual(controller.terminateCount, 0);
}

- (void)testChoosingRestartNowLaunchesANewInstanceAndThenTerminates
{
	PBStubPrefsWindowController *controller = [[PBStubPrefsWindowController alloc] init];

	[controller changeLanguage:[self popupSelectingLanguage:PBAppLanguageSettingEnglish]];

	XCTAssertEqual([PBGitDefaults appLanguage], PBAppLanguageSettingEnglish);
	XCTAssertEqual(controller.presentedAlerts.count, 1u);
	XCTAssertEqual(controller.launchCount, 1);
	XCTAssertEqual(controller.terminateCount, 1);
}

- (void)testALaunchFailureShowsAnErrorAndLeavesGitXRunning
{
	PBStubPrefsWindowController *controller = [[PBStubPrefsWindowController alloc] init];
	NSError *error = [NSError errorWithDomain:@"net.phere.GitXTests" code:1 userInfo:nil];
	controller.launchHandler = ^(void (^completion)(NSError *error)) {
		completion(error);
	};

	[controller changeLanguage:[self popupSelectingLanguage:PBAppLanguageSettingEnglish]];

	XCTAssertEqual([PBGitDefaults appLanguage], PBAppLanguageSettingEnglish);
	XCTAssertEqual(controller.presentedAlerts.count, 2u);
	XCTAssertEqualObjects(controller.presentedAlerts.lastObject.messageText, @"Could Not Restart GitX");
	XCTAssertTrue([controller.presentedAlerts.lastObject.informativeText containsString:error.localizedDescription]);
	XCTAssertEqual(controller.launchCount, 1);
	XCTAssertEqual(controller.terminateCount, 0);
}

- (void)testRestartingWithUnfinishedCommitMessagesWarnsAndCanBeCancelled
{
	PBStubPrefsWindowController *controller = [[PBStubPrefsWindowController alloc] init];
	controller.unfinishedCommitMessageDrafts = YES;
	__block NSInteger alerts = 0;
	controller.alertHandler = ^NSModalResponse(NSAlert *alert) {
		alerts++;
		return alerts == 1 ? NSAlertFirstButtonReturn : NSAlertSecondButtonReturn;
	};

	[controller changeLanguage:[self popupSelectingLanguage:PBAppLanguageSettingEnglish]];

	XCTAssertEqual(controller.presentedAlerts.count, 2u);
	XCTAssertEqualObjects(controller.presentedAlerts.lastObject.messageText, @"Unfinished Commit Messages");
	XCTAssertEqual(controller.launchCount, 0);
	XCTAssertEqual(controller.terminateCount, 0);
}

- (void)testRestartingAfterConfirmingTheWarningDiscardsTheDraftsAndRestarts
{
	PBStubPrefsWindowController *controller = [[PBStubPrefsWindowController alloc] init];
	controller.unfinishedCommitMessageDrafts = YES;

	[controller changeLanguage:[self popupSelectingLanguage:PBAppLanguageSettingEnglish]];

	XCTAssertEqual(controller.presentedAlerts.count, 2u);
	XCTAssertEqual(controller.launchCount, 1);
	XCTAssertEqual(controller.terminateCount, 1);
}

- (NSPopUpButton *)popupSelectingLanguage:(PBAppLanguageSetting)language
{
	NSPopUpButton *popup = [[NSPopUpButton alloc] initWithFrame:NSZeroRect pullsDown:NO];
	NSArray<NSNumber *> *languages = @[
		@(PBAppLanguageSettingSystem),
		@(PBAppLanguageSettingEnglish),
		@(PBAppLanguageSettingSimplifiedChinese),
	];
	for (NSNumber *languageNumber in languages) {
		[popup addItemWithTitle:[NSString stringWithFormat:@"Language %@", languageNumber]];
		popup.lastItem.tag = languageNumber.integerValue;
	}
	[popup selectItemWithTag:language];
	return popup;
}

- (void)testTheLanguageChooserShowsEveryChoiceAndTheStoredOne
{
	[PBGitDefaults setAppLanguage:PBAppLanguageSettingSimplifiedChinese];

	PBPrefsWindowController *controller = (PBPrefsWindowController *)[PBPrefsWindowController sharedPrefsWindowController];
	(void)[controller window];
	[controller populateLanguages];

	NSPopUpButton *popup = [controller valueForKey:@"languagePopup"];
	XCTAssertNotNil(popup);
	XCTAssertEqual(popup.numberOfItems, 3);
	XCTAssertEqual([popup itemAtIndex:0].tag, PBAppLanguageSettingSystem);
	XCTAssertEqual([popup itemAtIndex:1].tag, PBAppLanguageSettingEnglish);
	XCTAssertEqual([popup itemAtIndex:2].tag, PBAppLanguageSettingSimplifiedChinese);
	XCTAssertEqual(popup.selectedTag, PBAppLanguageSettingSimplifiedChinese);

	[controller close];
}

@end
