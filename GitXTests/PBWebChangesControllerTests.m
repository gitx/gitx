#import <XCTest/XCTest.h>
#import <objc/runtime.h>

#import "PBWebChangesController.h"

@interface PBWebChangesController (CopyTests)
- (void)copy:(NSString *)text;
@end

static NSPasteboard *PBWebChangesTestPasteboard;

static NSPasteboard *PBWebChangesTestGeneralPasteboard(id receiver, SEL selector)
{
	return PBWebChangesTestPasteboard;
}

@interface PBWebChangesRecordingPasteboard : NSObject
@property (nonatomic, copy) NSString *copiedText;
@end
@implementation PBWebChangesRecordingPasteboard
- (NSInteger)declareTypes:(NSArray *)types owner:(id)owner
{
	return 0;
}
- (BOOL)setString:(NSString *)string forType:(NSPasteboardType)type
{
	self.copiedText = string;
	return YES;
}
@end

@interface PBWebChangesControllerTests : XCTestCase
@end

@implementation PBWebChangesControllerTests

- (NSString *)copiedText:(NSString *)text
{
	PBWebChangesTestPasteboard = [NSPasteboard pasteboardWithUniqueName];
	Method method = class_getClassMethod(NSPasteboard.class, @selector(generalPasteboard));
	IMP original = method_setImplementation(method, (IMP)PBWebChangesTestGeneralPasteboard);
	@try {
		[[PBWebChangesController new] copy:text];
		return [PBWebChangesTestPasteboard stringForType:NSPasteboardTypeString];
	} @finally {
		method_setImplementation(method, original);
		[PBWebChangesTestPasteboard releaseGlobally];
		PBWebChangesTestPasteboard = nil;
	}
}

- (void)testCopyRemovesOnePrefixCharacterFromEveryNonemptyLine
{
	XCTAssertEqualObjects([self copiedText:@" line one\n+line two\n\n end\n"], @"line one\nline two\n\nend\n");
	XCTAssertEqualObjects([self copiedText:@""], @"");
	XCTAssertEqualObjects([self copiedText:@"+"], @"");
}

- (void)testCopyPreservesUnicodeAfterThePrefix
{
	XCTAssertEqualObjects([self copiedText:@"+\U0001F680 launch\n+\u00E9"], @"\U0001F680 launch\n\u00E9");
}

- (void)testCopyRemovesOneUTF16CodeUnitRatherThanOneGrapheme
{
	PBWebChangesRecordingPasteboard *pasteboard = [PBWebChangesRecordingPasteboard new];
	PBWebChangesTestPasteboard = (NSPasteboard *)(id)pasteboard;
	Method method = class_getClassMethod(NSPasteboard.class, @selector(generalPasteboard));
	IMP original = method_setImplementation(method, (IMP)PBWebChangesTestGeneralPasteboard);
	@try {
		[[PBWebChangesController new] copy:@"\U0001F680x"];
		XCTAssertEqual(pasteboard.copiedText.length, 2u);
		XCTAssertEqual([pasteboard.copiedText characterAtIndex:0], (unichar)0xDE80);
		XCTAssertEqual([pasteboard.copiedText characterAtIndex:1], (unichar)'x');
		unichar input[] = {'+', 0xDE80, 'x'};
		[[PBWebChangesController new] copy:[NSString stringWithCharacters:input length:3]];
		XCTAssertEqual(pasteboard.copiedText.length, 2u);
		XCTAssertEqual([pasteboard.copiedText characterAtIndex:0], (unichar)0xDE80);
	} @finally {
		method_setImplementation(method, original);
		PBWebChangesTestPasteboard = nil;
	}
}

@end
