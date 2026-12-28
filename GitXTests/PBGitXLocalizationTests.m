#import <XCTest/XCTest.h>

@interface PBGitXLocalizationTests : XCTestCase
@end

@implementation PBGitXLocalizationTests

- (void)testTheDevelopmentRegionIsALocalizationTheAppContains
{
	NSBundle *application = [NSBundle mainBundle];

	XCTAssertTrue([application.localizations containsObject:application.developmentLocalization],
				  @"a window with no translation is only found through the development region, but \"%@\" is not one of %@",
				  application.developmentLocalization, application.localizations);
}

@end
