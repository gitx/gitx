#import <XCTest/XCTest.h>

#import "GitXTextView.h"

@interface GitXTextViewProbe : GitXTextView
@end
@implementation GitXTextViewProbe
@end

@interface GitXTextViewTests : XCTestCase
@property (nonatomic, copy) NSDictionary *savedDefaults;
@end

@implementation GitXTextViewTests

- (NSDictionary<NSString *, NSString *> *)preferenceKeys
{
	return @{
		@"automaticDashSubstitutionEnabled" : @"GitXTextViewAutomaticDashSubstitutionEnabled",
		@"automaticDataDetectionEnabled" : @"GitXTextViewAutomaticDataDetectionEnabled",
		@"automaticLinkDetectionEnabled" : @"GitXTextViewAutomaticLinkDetectionEnabled",
		@"automaticQuoteSubstitutionEnabled" : @"GitXTextViewAutomaticQuoteSubstitutionEnabled",
		@"automaticSpellingCorrectionEnabled" : @"GitXTextViewAutomaticSpellingCorrectionEnabled",
		@"automaticTextReplacementEnabled" : @"GitXTextViewAutomaticTextReplacementEnabled",
		@"smartInsertDeleteEnabled" : @"GitXTextViewSmartInsertDeleteEnabled",
	};
}

- (void)setUp
{
	[super setUp];
	[GitXTextView class];
	NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
	NSDictionary *persistent = [defaults persistentDomainForName:NSBundle.mainBundle.bundleIdentifier];
	NSMutableDictionary *saved = [NSMutableDictionary dictionary];
	for (NSString *key in self.preferenceKeys.allValues) {
		saved[key] = persistent[key] ?: NSNull.null;
		[defaults removeObjectForKey:key];
	}
	self.savedDefaults = saved;
}

- (void)tearDown
{
	NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
	[self.savedDefaults enumerateKeysAndObjectsUsingBlock:^(NSString *key, id value, BOOL *stop) {
		if (value == NSNull.null) {
			[defaults removeObjectForKey:key];
		} else {
			[defaults setObject:value forKey:key];
		}
	}];
	[super tearDown];
}

- (void)testRegisteredDefaults
{
	NSDictionary *expected = @{
		@"automaticDashSubstitutionEnabled" : @NO,
		@"automaticDataDetectionEnabled" : @NO,
		@"automaticLinkDetectionEnabled" : @YES,
		@"automaticQuoteSubstitutionEnabled" : @NO,
		@"automaticSpellingCorrectionEnabled" : @NO,
		@"automaticTextReplacementEnabled" : @NO,
		@"smartInsertDeleteEnabled" : @YES,
	};
	NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
	for (NSString *property in expected) {
		XCTAssertEqual([defaults boolForKey:self.preferenceKeys[property]], [expected[property] boolValue], @"%@", property);
	}
}

- (void)testSettersPersistBothValues
{
	GitXTextView *view = [[GitXTextView alloc] initWithFrame:NSZeroRect];
	NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
	for (NSString *property in self.preferenceKeys) {
		for (NSNumber *value in @[ @YES, @NO ]) {
			[view setValue:value forKey:property];
			XCTAssertEqual([defaults boolForKey:self.preferenceKeys[property]], value.boolValue, @"%@", property);
			XCTAssertEqual([[view valueForKey:property] boolValue], value.boolValue, @"%@", property);
		}
	}
}

- (void)testAwakeLoadsPreferences
{
	GitXTextView *view = [[GitXTextView alloc] initWithFrame:NSZeroRect];
	NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
	for (NSString *property in self.preferenceKeys) {
		BOOL oppositeDefault = ![defaults boolForKey:self.preferenceKeys[property]];
		[defaults setBool:oppositeDefault forKey:self.preferenceKeys[property]];
	}
	[view awakeFromNib];
	for (NSString *property in self.preferenceKeys) {
		XCTAssertEqual([[view valueForKey:property] boolValue], [defaults boolForKey:self.preferenceKeys[property]], @"%@", property);
	}
}

- (void)testObjectiveCSubclassLoadsAndPersistsPreferences
{
	GitXTextViewProbe *view = [[GitXTextViewProbe alloc] initWithFrame:NSZeroRect];
	NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
	[defaults setBool:YES forKey:self.preferenceKeys[@"automaticDashSubstitutionEnabled"]];
	[view awakeFromNib];
	XCTAssertTrue(view.automaticDashSubstitutionEnabled);
	view.automaticDashSubstitutionEnabled = NO;
	XCTAssertFalse([defaults boolForKey:self.preferenceKeys[@"automaticDashSubstitutionEnabled"]]);
}

@end
