#import <XCTest/XCTest.h>
#import <objc/runtime.h>

#import "ApplicationController.h"
#import "PBGitBinary.h"

@interface ApplicationController (UpdaterTesting)
- (NSArray *)feedParametersForUpdater:(id)updater sendingSystemProfile:(BOOL)sendingProfile;
@end

@interface ApplicationControllerUpdaterTests : XCTestCase
@end

static NSUInteger versionRequests;

static NSString *PBUnavailableGitVersion(id object, SEL selector)
{
	versionRequests++;
	return nil;
}

@implementation ApplicationControllerUpdaterTests

- (void)testNoFeedParametersAreSentWithoutTheSystemProfile
{
	ApplicationController *controller = [ApplicationController new];
	NSArray *parameters = [controller feedParametersForUpdater:nil sendingSystemProfile:NO];

	XCTAssertEqualObjects(parameters, @[]);
	XCTAssertTrue([parameters isKindOfClass:NSMutableArray.class]);
}

- (void)testFeedParametersContainAvailableGitAndAppVersions
{
	ApplicationController *controller = [ApplicationController new];
	id appVersion = [NSBundle.mainBundle.infoDictionary valueForKey:@"CFBundleGitVersion"];
	NSString *gitVersion = [PBGitBinary version];
	NSMutableArray *expected = [NSMutableArray array];
	if (appVersion) {
		[expected addObject:@{ @"key": @"CFBundleGitVersion", @"displayKey": @"Full Version",
							  @"value": appVersion, @"displayValue": appVersion }];
	}
	if (gitVersion) {
		[expected addObject:@{ @"key": @"gitVersion", @"displayKey": @"git Version",
							  @"value": gitVersion, @"displayValue": gitVersion }];
	}

	XCTAssertEqualObjects([controller feedParametersForUpdater:nil sendingSystemProfile:YES], expected);
}

- (void)testGitVersionIsRequestedOnlyWhenSendingTheProfile
{
	Method method = class_getClassMethod(PBGitBinary.class, @selector(version));
	IMP previous = method_setImplementation(method, (IMP)PBUnavailableGitVersion);
	versionRequests = 0;
	@try {
		ApplicationController *controller = [ApplicationController new];
		[controller feedParametersForUpdater:nil sendingSystemProfile:NO];
		XCTAssertEqual(versionRequests, 0u);

		NSArray *parameters = [controller feedParametersForUpdater:nil sendingSystemProfile:YES];
		XCTAssertEqual(versionRequests, 1u);
		for (NSDictionary *parameter in parameters)
			XCTAssertNotEqualObjects(parameter[@"key"], @"gitVersion");
	} @finally {
		method_setImplementation(method, previous);
	}
}

@end
