#import <XCTest/XCTest.h>
#import "PBError.h"

@interface PBErrorTests : XCTestCase
@end
@implementation PBErrorTests

- (void)testDescriptionAndReasonOverrideUserInfoWithoutMutatingIt
{
	NSError *existing = [NSError errorWithDomain:@"existing" code:1 userInfo:nil];
	NSMutableDictionary *userInfo = [@{
		NSLocalizedDescriptionKey : @"old description",
		NSLocalizedFailureReasonErrorKey : @"old reason",
		NSUnderlyingErrorKey : existing,
		@"extra" : @"value",
		@42 : @"non-string key"
	} mutableCopy];

	NSError *error = [NSError pb_errorWithDescription:@"description" failureReason:@"reason" userInfo:userInfo];

	XCTAssertEqualObjects(error.domain, PBGitXErrorDomain);
	XCTAssertEqual(error.code, 0);
	XCTAssertEqualObjects(error.localizedDescription, @"description");
	XCTAssertEqualObjects(error.localizedFailureReason, @"reason");
	XCTAssertEqual(error.userInfo[NSUnderlyingErrorKey], existing);
	XCTAssertEqualObjects(error.userInfo[@"extra"], @"value");
	XCTAssertEqualObjects([(NSDictionary *)error.userInfo objectForKey:@42], @"non-string key");
	XCTAssertEqualObjects(userInfo[NSLocalizedDescriptionKey], @"old description");
}

- (void)testExplicitUnderlyingErrorTakesPrecedence
{
	NSError *existing = [NSError errorWithDomain:@"old" code:1 userInfo:nil];
	NSError *underlying = [NSError errorWithDomain:@"new" code:2 userInfo:nil];
	NSError *error = [NSError pb_errorWithDescription:@"description"
										failureReason:@"reason"
									  underlyingError:underlying
											 userInfo:@{NSUnderlyingErrorKey : existing}];
	XCTAssertEqual(error.userInfo[NSUnderlyingErrorKey], underlying);
}

- (void)testMutableDescriptionAndReasonKeepTheirIdentity
{
	NSMutableString *description = [NSMutableString stringWithString:@"description"];
	NSMutableString *reason = [NSMutableString stringWithString:@"reason"];
	NSError *error = [NSError pb_errorWithDescription:description failureReason:reason];

	XCTAssertEqual(error.userInfo[NSLocalizedDescriptionKey], description);
	XCTAssertEqual(error.userInfo[NSLocalizedFailureReasonErrorKey], reason);
	[description appendString:@"!"];
	XCTAssertEqualObjects(error.localizedDescription, @"description!");
}

- (void)testMissingRequiredTextRaisesAnAssertion
{
	XCTAssertThrowsSpecificNamed([NSError pb_errorWithDescription:nil failureReason:@"reason"],
								 NSException, NSInternalInconsistencyException);
	XCTAssertThrowsSpecificNamed([NSError pb_errorWithDescription:@"description" failureReason:nil],
								 NSException, NSInternalInconsistencyException);
}

- (void)testReturnErrorHelpersAndLazyBuilder
{
	NSError *error = nil;
	XCTAssertFalse(PBReturnErrorWithUserInfo(&error, @"description", @"reason", @{@"extra" : @"value"}));
	XCTAssertEqualObjects(error.userInfo[@"extra"], @"value");
	__block BOOL invoked = NO;
	NSError * (^builder)(void) = ^{
		invoked = YES;
		return error;
	};
	XCTAssertFalse(PBReturnErrorWithBuilder(NULL, builder));
	XCTAssertFalse(invoked);
	NSError *built = nil;
	XCTAssertFalse(PBReturnErrorWithBuilder(&built, builder));
	XCTAssertTrue(invoked);
	XCTAssertEqual(built, error);
}

@end
