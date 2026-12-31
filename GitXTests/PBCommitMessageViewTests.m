#import <XCTest/XCTest.h>
#import <objc/runtime.h>

#import "PBCommitMessageView.h"
#import "PBGitCommitController.h"
#import "PBGitRepository.h"

@interface PBCommitMessageTestRepository : PBGitRepository
@property (nonatomic, copy) NSString *testWorkingDirectory;
@end

@implementation PBCommitMessageTestRepository
- (NSString *)workingDirectory
{
	return self.testWorkingDirectory;
}
@end

@interface PBCommitMessageTestDrag : NSObject
@property (nonatomic, strong) NSPasteboard *draggingPasteboard;
@end
@implementation PBCommitMessageTestDrag
@end

@interface PBCommitMessageDisplayProbe : PBCommitMessageView
@property (nonatomic) BOOL markedForDisplay;
@end
@implementation PBCommitMessageDisplayProbe
- (void)setNeedsDisplay:(BOOL)needsDisplay
{
	[super setNeedsDisplay:needsDisplay];
	self.markedForDisplay = needsDisplay;
}
@end

static BOOL PBCommitMessageTestSuperDrag(id view, SEL selector, id sender)
{
	return YES;
}

@interface PBCommitMessageViewTests : XCTestCase
@end

@implementation PBCommitMessageViewTests

- (void)testCommitNibInstantiatesAndConnectsTheView
{
	NSArray *keys = @[
		@"GitXTextViewAutomaticDashSubstitutionEnabled",
		@"GitXTextViewAutomaticDataDetectionEnabled",
		@"GitXTextViewAutomaticLinkDetectionEnabled",
		@"GitXTextViewAutomaticQuoteSubstitutionEnabled",
		@"GitXTextViewAutomaticSpellingCorrectionEnabled",
		@"GitXTextViewAutomaticTextReplacementEnabled",
		@"GitXTextViewSmartInsertDeleteEnabled",
	];
	NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
	NSDictionary *persistent = [defaults persistentDomainForName:NSBundle.mainBundle.bundleIdentifier];
	@try {
		PBGitCommitController *controller = [PBGitCommitController new];
		NSNib *nib = [[NSNib alloc] initWithNibNamed:@"PBGitCommitView" bundle:nil];
		NSArray *objects;
		XCTAssertTrue([nib instantiateWithOwner:controller topLevelObjects:&objects]);
		PBCommitMessageView *view = [controller valueForKey:@"commitMessageView"];
		XCTAssertTrue([view isKindOfClass:PBCommitMessageView.class]);
		XCTAssertEqual(view.delegate, controller);
	} @finally {
		for (NSString *key in keys) {
			if (persistent[key]) {
				[defaults setObject:persistent[key] forKey:key];
			} else {
				[defaults removeObjectForKey:key];
			}
		}
	}
}

- (BOOL)performDragWithView:(PBCommitMessageView *)view pasteboard:(NSPasteboard *)pasteboard
{
	PBCommitMessageTestDrag *drag = [PBCommitMessageTestDrag new];
	drag.draggingPasteboard = pasteboard;
	Method method = class_getInstanceMethod(NSTextView.class, @selector(performDragOperation:));
	IMP original = method_setImplementation(method, (IMP)PBCommitMessageTestSuperDrag);
	@try {
		return [view performDragOperation:(id<NSDraggingInfo>)drag];
	} @finally {
		method_setImplementation(method, original);
	}
}

- (void)testFileDragRewritesOnlyPathsInsideTheWorkingDirectory
{
	PBCommitMessageView *view = [[PBCommitMessageView alloc] initWithFrame:NSZeroRect];
	PBCommitMessageTestRepository *repository = [PBCommitMessageTestRepository new];
	repository.testWorkingDirectory = @"/tmp/gitx-commit";
	view.repository = repository;
	NSPasteboard *pasteboard = [NSPasteboard pasteboardWithUniqueName];
	[pasteboard writeObjects:@[
		[NSURL fileURLWithPath:@"/tmp/gitx-commit/sub/file.txt"],
		[NSURL fileURLWithPath:@"/tmp/gitx-commit-other/file.txt"],
		[NSURL fileURLWithPath:@"/tmp/gitx-commit"],
	]];
	XCTAssertTrue([self performDragWithView:view pasteboard:pasteboard]);
	NSArray *strings = [pasteboard readObjectsForClasses:@[ NSString.class ] options:nil];
	XCTAssertEqualObjects(strings, (@[ @"sub/file.txt", @"/tmp/gitx-commit-other/file.txt", @"/tmp/gitx-commit" ]));
	[pasteboard releaseGlobally];
}

- (void)testFileDragWithoutARepositoryLeavesPasteboardUnchanged
{
	PBCommitMessageView *view = [[PBCommitMessageView alloc] initWithFrame:NSZeroRect];
	NSPasteboard *pasteboard = [NSPasteboard pasteboardWithUniqueName];
	NSURL *url = [NSURL fileURLWithPath:@"/tmp/gitx-commit/file.txt"];
	[pasteboard writeObjects:@[ url ]];
	XCTAssertTrue([self performDragWithView:view pasteboard:pasteboard]);
	NSArray *urls = [pasteboard readObjectsForClasses:@[ NSURL.class ] options:@{NSPasteboardURLReadingFileURLsOnlyKey : @YES}];
	XCTAssertEqualObjects(urls, (@[ url ]));
	[pasteboard releaseGlobally];
}

- (void)testPreferenceChangesInvalidateTheView
{
	PBCommitMessageDisplayProbe *view = [[PBCommitMessageDisplayProbe alloc] initWithFrame:NSMakeRect(0, 0, 100, 100)];
	[view awakeFromNib];
	NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
	NSArray *keys = @[ @"PBCommitMessageViewHasVerticalLine", @"PBCommitMessageViewVerticalLineLength", @"PBCommitMessageViewVerticalBodyLineLength" ];
	NSDictionary *persistent = [defaults persistentDomainForName:NSBundle.mainBundle.bundleIdentifier];
	for (NSString *key in keys) {
		id original = persistent[key];
		NSInteger value = [defaults integerForKey:key];
		view.markedForDisplay = NO;
		[defaults setValue:@(value + 1) forKey:key];
		XCTAssertTrue(view.markedForDisplay, @"%@", key);
		if (original) {
			[defaults setObject:original forKey:key];
		} else {
			[defaults removeObjectForKey:key];
		}
	}
}

- (NSBitmapImageRep *)renderView:(PBCommitMessageView *)view
{
	NSBitmapImageRep *bitmap = [[NSBitmapImageRep alloc] initWithBitmapDataPlanes:NULL
																	   pixelsWide:240
																	   pixelsHigh:80
																	bitsPerSample:8
																  samplesPerPixel:4
																		 hasAlpha:YES
																		 isPlanar:NO
																   colorSpaceName:NSDeviceRGBColorSpace
																	  bytesPerRow:0
																	 bitsPerPixel:0];
	[NSGraphicsContext saveGraphicsState];
	[NSGraphicsContext setCurrentContext:[NSGraphicsContext graphicsContextWithBitmapImageRep:bitmap]];
	[view drawRect:view.bounds];
	[NSGraphicsContext restoreGraphicsState];
	return bitmap;
}

- (void)testGuidesAreDrawnAtConfiguredColumnsOnlyWhenEnabled
{
	PBCommitMessageView *view = [[PBCommitMessageView alloc] initWithFrame:NSMakeRect(0, 0, 240, 80)];
	view.font = [NSFont monospacedSystemFontOfSize:12 weight:NSFontWeightRegular];
	NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
	NSArray *keys = @[ @"PBCommitMessageViewHasVerticalLine", @"PBCommitMessageViewVerticalLineLength", @"PBCommitMessageViewVerticalBodyLineLength" ];
	NSDictionary *persistent = [defaults persistentDomainForName:NSBundle.mainBundle.bundleIdentifier];
	@try {
		[defaults setInteger:4 forKey:keys[1]];
		[defaults setInteger:12 forKey:keys[2]];
		[defaults setBool:NO forKey:keys[0]];
		NSBitmapImageRep *withoutGuides = [self renderView:view];
		[defaults setBool:YES forKey:keys[0]];
		NSBitmapImageRep *withGuides = [self renderView:view];
		CGFloat width = [@" " sizeWithAttributes:view.typingAttributes].width;
		CGFloat padding = view.textContainer.lineFragmentPadding;
		NSInteger first = (NSInteger)(padding + 4 * width);
		NSInteger body = (NSInteger)(padding + 12 * width);
		XCTAssertNotEqualObjects([withoutGuides colorAtX:first y:40], [withGuides colorAtX:first y:40]);
		XCTAssertNotEqualObjects([withoutGuides colorAtX:body y:40], [withGuides colorAtX:body y:40]);
	} @finally {
		for (NSString *key in keys) {
			if (persistent[key]) {
				[defaults setObject:persistent[key] forKey:key];
			} else {
				[defaults removeObjectForKey:key];
			}
		}
	}
}

@end
