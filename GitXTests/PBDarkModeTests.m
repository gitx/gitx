#import <XCTest/XCTest.h>

#import "NSAppearance+PBDarkMode.h"

@interface PBDarkModeTests : XCTestCase
@end

@implementation PBDarkModeTests

- (void)tearDown
{
	[NSApp registerObserverForAppearanceChanges:NSApp.delegate];
	[super tearDown];
}

- (void)notifyAppearanceChanged
{
	[NSApp willChangeValueForKey:@"effectiveAppearance"];
	[NSApp didChangeValueForKey:@"effectiveAppearance"];
}

- (void)testAppearanceMatching
{
	XCTAssertFalse([[NSAppearance appearanceNamed:NSAppearanceNameAqua] isDarkMode]);
	XCTAssertTrue([[NSAppearance appearanceNamed:NSAppearanceNameDarkAqua] isDarkMode]);
	XCTAssertEqual(NSApp.isDarkMode, NSApp.effectiveAppearance.isDarkMode);
}

- (void)testRegistrationReplacesPreviousObserver
{
	NSObject *first = [NSObject new];
	NSObject *second = [NSObject new];
	NSMutableArray *notifications = [NSMutableArray array];
	id token = [NSNotificationCenter.defaultCenter addObserverForName:PBEffectiveAppearanceChanged
															   object:nil
																queue:nil
														   usingBlock:^(NSNotification *notification) {
															   [notifications addObject:notification.object];
														   }];
	[NSApp registerObserverForAppearanceChanges:first];
	[self notifyAppearanceChanged];
	[NSApp registerObserverForAppearanceChanges:second];
	[self notifyAppearanceChanged];

	[NSNotificationCenter.defaultCenter removeObserver:token];
	XCTAssertEqualObjects(notifications, (@[ first, second ]));
}

- (void)testRegistrationDoesNotRetainObserver
{
	__weak NSObject *weakObserver;
	__block NSUInteger count = 0;
	id token = [NSNotificationCenter.defaultCenter addObserverForName:PBEffectiveAppearanceChanged
															   object:nil
																queue:nil
														   usingBlock:^(__unused NSNotification *notification) {
															   count++;
														   }];
	@autoreleasepool {
		NSObject *observer = [NSObject new];
		weakObserver = observer;
		[NSApp registerObserverForAppearanceChanges:observer];
	}

	XCTAssertNil(weakObserver);
	[self notifyAppearanceChanged];
	[NSNotificationCenter.defaultCenter removeObserver:token];
	XCTAssertEqual(count, 0u);
}

@end
