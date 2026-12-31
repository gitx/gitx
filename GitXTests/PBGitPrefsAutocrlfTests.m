//
//  PBGitPrefsAutocrlfTests.m
//  GitXTests
//

#import <XCTest/XCTest.h>
#import "PBGitPrefsWindowController.h"
#import "PBGitRepository.h"

// The controller finds the "no value" row of a core.autocrlf pop up by this
// tag. The suite names it the same way the drag suite names the pasteboard
// type it drives, so that the nib and the controller cannot drift apart
// without a test saying so.
static const NSInteger PBGitPrefsAutocrlfUnsetTag = -1;

@interface PBGitPrefsWindowController (BooleanTesting)
- (BOOL)boolValueForConfigString:(nullable NSString *)value;
- (BOOL)stringValue:(nullable NSString *)newValue isEqualToConfigValue:(nullable NSString *)oldValue;
- (void)loadValues;
@end

@interface PBGitPrefsPresentationProbe : PBGitPrefsWindowController
@property BOOL loadedValues;
@property BOOL outletsReady;
@property BOOL closed;
@end

@implementation PBGitPrefsPresentationProbe
- (void)loadValues
{
	self.loadedValues = YES;
	self.outletsReady = self.localAutocrlfPopUp != nil && self.repositoryPrefsView != nil;
}
- (void)close
{
	self.closed = YES;
}
@end

@interface PBGitPrefsConfigProbe : NSObject
@property (nonatomic, copy) NSDictionary *localConfig;
@property (nonatomic, copy) NSDictionary *globalConfig;
@property BOOL failGlobal;
@property (nonatomic, strong) NSMutableArray *writes;
@end

@implementation PBGitPrefsConfigProbe
- (NSDictionary *)gitConfigDictionaryForScope:(PBGitConfigScope)scope error:(NSError **)error
{
	if (scope == PBGitConfigScopeGlobal && self.failGlobal) {
		if (error)
			*error = [NSError errorWithDomain:@"test" code:1 userInfo:@{ NSLocalizedDescriptionKey: @"Cannot read global config" }];
		return nil;
	}
	return scope == PBGitConfigScopeLocal ? self.localConfig : self.globalConfig;
}
- (BOOL)setGitConfigValue:(NSString *)value forKey:(NSString *)key scope:(PBGitConfigScope)scope error:(NSError **)error
{
	[self.writes addObject:@{ @"key": key, @"value": value ?: NSNull.null, @"scope": @(scope) }];
	return YES;
}
@end

@interface PBGitPrefsAutocrlfTests : XCTestCase
@property (nonatomic, strong) PBGitPrefsWindowController *controller;
@end

@implementation PBGitPrefsAutocrlfTests

- (void)setUp
{
	[super setUp];

	self.controller = [[PBGitPrefsWindowController alloc] initWithWindowNibName:@"PBGitPrefsWindowController"];
	(void)[self.controller window]; // force the nib, and with it our outlets, to load
}

- (void)tearDown
{
	self.controller = nil;
	[super tearDown];
}

- (void)assertPopUp:(NSPopUpButton *)popUp named:(NSString *)name
{
	XCTAssertNotNil(popUp, @"the %@ pop up should be wired to the nib", name);

	NSMutableArray *taggedTitles = [NSMutableArray array];
	NSMutableArray *untaggedTitles = [NSMutableArray array];
	for (NSMenuItem *item in popUp.itemArray) {
		if (item.tag == PBGitPrefsAutocrlfUnsetTag)
			[taggedTitles addObject:item.title];
		else
			[untaggedTitles addObject:item.title];
	}

	XCTAssertEqual(taggedTitles.count, (NSUInteger)1, @"the %@ pop up should mark exactly one row as the unset row", name);
	XCTAssertEqualObjects(untaggedTitles, (@[ @"false", @"true", @"input" ]), @"every other row of the %@ pop up should read as a value git accepts", name);
}

- (void)testTheRepositoryPopUpMarksTheRowThatStandsForNoValue
{
	[self assertPopUp:self.controller.localAutocrlfPopUp named:@"repository"];
}

- (void)testTheGlobalPopUpMarksTheRowThatStandsForNoValue
{
	[self assertPopUp:self.controller.globalAutocrlfPopUp named:@"global"];
}

- (void)testBooleanConfigStringsRetainGitXInterpretation
{
	XCTAssertTrue([self.controller boolValueForConfigString:nil]);
	for (NSString *value in @[ @"", @"true", @"TRUE", @"1", @"Yes", @"YES" ])
		XCTAssertTrue([self.controller boolValueForConfigString:value], @"%@", value);
	for (NSString *value in @[ @"false", @"0", @"no", @"on", @" true ", @"2" ])
		XCTAssertFalse([self.controller boolValueForConfigString:value], @"%@", value);
}

- (void)testPresentationLoadsTheNibBeforeTheValues
{
	PBGitPrefsPresentationProbe *controller = [[PBGitPrefsPresentationProbe alloc] initWithWindowNibName:@"PBGitPrefsWindowController"];
	[controller showWindow:nil];
	XCTAssertTrue(controller.loadedValues);
	XCTAssertTrue(controller.outletsReady);
	[controller.window close];
}

- (void)testConfigComparisonTreatsNilAndEmptyAsUnset
{
	XCTAssertTrue([self.controller stringValue:nil isEqualToConfigValue:@""]);
	XCTAssertTrue([self.controller stringValue:@"" isEqualToConfigValue:nil]);
	XCTAssertTrue([self.controller stringValue:@"value" isEqualToConfigValue:@"value"]);
	XCTAssertFalse([self.controller stringValue:@"value" isEqualToConfigValue:@"Value"]);
	XCTAssertFalse([self.controller stringValue:@"\u00e9" isEqualToConfigValue:@"e\u0301"]);
	XCTAssertFalse([self.controller stringValue:@"value" isEqualToConfigValue:nil]);
}

- (void)testCancelDispatchesToSubclassClose
{
	PBGitPrefsPresentationProbe *controller = [[PBGitPrefsPresentationProbe alloc] initWithWindowNibName:@"PBGitPrefsWindowController"];
	[controller cancelOperation:nil];
	XCTAssertTrue(controller.closed);
}

- (void)testLoadingAndSavingConfigPreservesTheLocalOverrideRule
{
	PBGitPrefsConfigProbe *repository = [PBGitPrefsConfigProbe new];
	repository.localConfig = @{ @"user.name": @"local-user", @"merge.summary": @"true" };
	repository.globalConfig = @{ @"user.name": @"global-user", @"merge.summary": @"false" };
	repository.writes = [NSMutableArray array];
	self.controller.repository = (id)repository;
	[self.controller loadValues];

	XCTAssertEqualObjects(self.controller.localUserNameField.stringValue, @"local-user");
	XCTAssertEqual(self.controller.localMergeSummaryCheckbox.state, NSControlStateValueOn);
	XCTAssertEqual(self.controller.globalMergeSummaryCheckbox.state, NSControlStateValueOff);
	self.controller.localUserNameField.stringValue = @"global-user";
	[self.controller save:nil];

	XCTAssertEqualObjects(repository.writes, (@[ @{ @"key": @"user.name", @"value": NSNull.null, @"scope": @(PBGitConfigScopeLocal) } ]));
}

- (void)testLoadingReportsGlobalConfigErrors
{
	PBGitPrefsConfigProbe *repository = [PBGitPrefsConfigProbe new];
	repository.localConfig = @{};
	repository.failGlobal = YES;
	self.controller.repository = (id)repository;
	[self.controller loadValues];

	XCTAssertEqualObjects(self.controller.repositoryErrorMessage.stringValue, @"Cannot read global config");
	XCTAssertEqualObjects(self.controller.globalErrorMessage.stringValue, @"Cannot read global config");
}

@end
