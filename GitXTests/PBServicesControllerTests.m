#import <XCTest/XCTest.h>
#import "PBServicesController.h"

@interface PBServicesController (Testing)
- (NSString *)completeSHA1For:(NSString *)sha error:(NSString **)error;
- (NSString *)runNameRevFor:(NSString *)text error:(NSString **)error;
@end

@interface PBServicesTestController : PBServicesController
@property (nonatomic, copy) NSString *calledMethod;
@property (nonatomic, copy) NSString *input;
@property (nonatomic, copy) NSString *result;
@end

@implementation PBServicesTestController
- (NSString *)completeSHA1For:(NSString *)sha error:(NSString **)error
{
	self.calledMethod = @"sha";
	self.input = sha;
	return self.result;
}
- (NSString *)runNameRevFor:(NSString *)text error:(NSString **)error
{
	self.calledMethod = @"name-rev";
	self.input = text;
	return self.result;
}
@end

@interface PBServicesControllerTests : XCTestCase
@end

@implementation PBServicesControllerTests

- (void)testMissingStringReportsError
{
	PBServicesTestController *controller = [[PBServicesTestController alloc] init];
	NSPasteboard *pasteboard = [NSPasteboard pasteboardWithUniqueName];
	[pasteboard declareTypes:@[ NSPasteboardTypeTIFF ] owner:nil];
	NSString *error = nil;

	[controller completeSha:pasteboard userData:nil error:&error];

	XCTAssertEqualObjects(error, @"Could not get data");
	XCTAssertNil(controller.calledMethod);
	[pasteboard releaseGlobally];
}

- (void)testSingleTokenUsesSHACompletionAndReplacesPasteboard
{
	PBServicesTestController *controller = [[PBServicesTestController alloc] init];
	controller.result = @"abcd (subject)";
	NSPasteboard *pasteboard = [NSPasteboard pasteboardWithUniqueName];
	[pasteboard setString:@"abcd" forType:NSPasteboardTypeString];
	NSString *error = nil;

	[controller completeSha:pasteboard userData:nil error:&error];

	XCTAssertEqualObjects(controller.calledMethod, @"sha");
	XCTAssertEqualObjects(controller.input, @"abcd");
	XCTAssertEqualObjects([pasteboard stringForType:NSPasteboardTypeString], controller.result);
	XCTAssertNil(error);
	[pasteboard releaseGlobally];
}

- (void)testTextWithSpacesUsesNameRevAndLeavesInputWhenItFails
{
	PBServicesTestController *controller = [[PBServicesTestController alloc] init];
	NSPasteboard *pasteboard = [NSPasteboard pasteboardWithUniqueName];
	[pasteboard setString:@"abcd efgh" forType:NSPasteboardTypeString];
	NSString *error = nil;

	[controller completeSha:pasteboard userData:nil error:&error];

	XCTAssertEqualObjects(controller.calledMethod, @"name-rev");
	XCTAssertEqualObjects(controller.input, @"abcd efgh");
	XCTAssertEqualObjects([pasteboard stringForType:NSPasteboardTypeString], @"abcd efgh");
	[pasteboard releaseGlobally];
}

@end
