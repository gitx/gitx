//
//  PBGitRevisionCellLayoutTests.m
//  GitXTests
//

#import <XCTest/XCTest.h>

#import "PBGitRevisionCell.h"
#import "PBGitRevisionRow.h"
#import "PBGitCommit.h"
#import "PBGitRef.h"
#import "PBGraphCellInfo.h"
#import "PBHistorySearchController.h"
#import "PBGitRepository.h"

// The cell draws the subject itself and lays its own text field out, so the
// only way to tell whether a row lines up is to ask it for the rectangles.
// -rectsForRefsinRect: is the one the drawing and layout paths both use;
// -rectAtIndex: probes a 10000pt tall rect for hit testing and says nothing
// about where a label sits in a row.
@interface PBGitRevisionCell (LayoutTests)
- (NSArray<NSValue *> *)rectsForRefsinRect:(NSRect)rect;
- (NSMutableDictionary *)attributesForRefLabel;
- (NSRect)rectForRefLabelText:(NSString *)name inRect:(NSRect)rect;
@end

@interface PBGitRevisionRow (Testing)
- (NSColor *)searchResultHighlightColorForRow:(NSInteger)row;
- (NSColor *)searchResultHighlightStrokeColorForRow:(NSInteger)row;
@end

@interface PBRevisionRowWindow : NSWindow
@property BOOL testKeyWindow;
@property (nonatomic, strong) NSResponder *testFirstResponder;
@end

@implementation PBRevisionRowWindow
- (BOOL)isKeyWindow
{
	return self.testKeyWindow;
}
- (NSResponder *)firstResponder
{
	return self.testFirstResponder;
}
@end

@interface PBRevisionRowForTesting : PBGitRevisionRow
@property BOOL testSelected;
@property (nonatomic, strong) NSWindow *testWindow;
@end

@implementation PBRevisionRowForTesting
- (BOOL)isSelected
{
	return self.testSelected;
}
- (NSWindow *)window
{
	return self.testWindow;
}
@end

@interface PBRevisionSearchForTesting : PBHistorySearchController
@property BOOL matches;
@property NSInteger lastRow;
@property NSUInteger queries;
@end

@implementation PBRevisionSearchForTesting
- (BOOL)isRowInSearchResults:(NSInteger)row
{
	self.lastRow = row;
	self.queries++;
	return self.matches;
}
@end

@interface PBGitRevisionRowTests : XCTestCase
@end

@implementation PBGitRevisionRowTests

- (void)testSearchResultColorsReflectSelectionAndWindowFocus
{
	PBRevisionRowForTesting *row = [[PBRevisionRowForTesting alloc] initWithFrame:NSMakeRect(0, 0, 100, 20)];
	PBRevisionRowWindow *window = [[PBRevisionRowWindow alloc] initWithContentRect:NSMakeRect(0, 0, 100, 20)
																		 styleMask:NSWindowStyleMaskBorderless
																		   backing:NSBackingStoreBuffered
																			 defer:NO];
	__attribute__((objc_precise_lifetime)) PBGitHistoryController *controller = [[PBGitHistoryController alloc] initWithRepository:[PBGitRepository new] superController:nil];
	__attribute__((objc_precise_lifetime)) NSTableView *list = [[NSClassFromString(@"GitX.PBCommitList") alloc] initWithFrame:NSZeroRect];
	XCTAssertNotNil(list);
	[controller setValue:list forKey:@"commitList"];
	row.controller = controller;
	row.testWindow = window;

	XCTAssertEqualObjects([row searchResultHighlightColorForRow:7],
						  [NSColor colorWithCalibratedRed:0.751f
													green:0.831f
													 blue:0.943f
													alpha:0.800f]);
	XCTAssertEqualObjects([row searchResultHighlightStrokeColorForRow:7], [NSColor colorWithCalibratedWhite:0 alpha:0.05f]);

	row.testSelected = YES;
	XCTAssertEqualObjects([row searchResultHighlightColorForRow:7], NSColor.unemphasizedSelectedContentBackgroundColor);
	XCTAssertEqualObjects([row searchResultHighlightStrokeColorForRow:7], [NSColor colorWithCalibratedWhite:0 alpha:0.30f]);

	window.testKeyWindow = YES;
	XCTAssertEqualObjects([row searchResultHighlightColorForRow:7], NSColor.selectedControlColor);
	window.testFirstResponder = list;
	XCTAssertEqualObjects([row searchResultHighlightColorForRow:7], NSColor.selectedContentBackgroundColor);
}

- (void)testDrawingConsultsTheSearchAndHighlightsMatchesWithoutACommitList
{
	PBRevisionRowForTesting *row = [[PBRevisionRowForTesting alloc] initWithFrame:NSMakeRect(0, 0, 100, 20)];
	__attribute__((objc_precise_lifetime)) PBGitHistoryController *controller = [[PBGitHistoryController alloc] initWithRepository:[PBGitRepository new] superController:nil];
	PBRevisionSearchForTesting *search = [PBRevisionSearchForTesting new];
	[controller setValue:search forKey:@"searchController"];
	row.controller = controller;

	NSImage *image = [[NSImage alloc] initWithSize:row.bounds.size];
	[image lockFocus];
	[row drawSelectionInRect:row.bounds];
	[row drawRect:row.bounds];
	[image unlockFocus];
	XCTAssertEqual(search.queries, 2u);
	XCTAssertEqual(search.lastRow, 0);
	NSBitmapImageRep *withoutMatch = [NSBitmapImageRep imageRepWithData:image.TIFFRepresentation];

	search.matches = YES;
	image = [[NSImage alloc] initWithSize:row.bounds.size];
	[image lockFocus];
	[row drawSelectionInRect:row.bounds];
	[row drawRect:row.bounds];
	[image unlockFocus];
	XCTAssertEqual(search.queries, 4u);
	XCTAssertEqual(search.lastRow, 0);
	NSBitmapImageRep *withMatch = [NSBitmapImageRep imageRepWithData:image.TIFFRepresentation];
	XCTAssertNotEqualObjects([withoutMatch colorAtX:50 y:10], [withMatch colorAtX:50 y:10]);
}

@end

// -[PBGitCommit refs] reads through to the repository's table, so a commit
// with no repository has none. This stub carries its own.
@interface PBLayoutTestCommit : PBGitCommit
@property (nonatomic, strong) NSMutableArray *stubRefs;
@end

@implementation PBLayoutTestCommit
- (NSMutableArray *)refs
{
	return self.stubRefs;
}
@end

@interface PBGitRevisionCellLayoutTests : XCTestCase
@end

@implementation PBGitRevisionCellLayoutTests

static const CGFloat kRowHeight = 20;
static const CGFloat kTextHeight = 14;

- (PBGitRevisionCell *)cellWithRefs:(NSArray<NSString *> *)refNames graphLine:(BOOL)hasGraphLine
{
	PBGitRevisionCell *cell = [[PBGitRevisionCell alloc] initWithFrame:NSMakeRect(0, 0, 400, kRowHeight)];

	NSTextField *field = [[NSTextField alloc] initWithFrame:NSMakeRect(0, 0, 400, kTextHeight)];
	[cell addSubview:field];
	cell.textField = field;

	PBLayoutTestCommit *commit = [PBLayoutTestCommit new];
	NSMutableArray *refs = [NSMutableArray array];
	for (NSString *name in refNames)
		[refs addObject:[PBGitRef refFromString:name]];
	commit.stubRefs = refs;

	if (hasGraphLine) {
		PBGraphCellInfo *info = [[PBGraphCellInfo alloc] initWithPosition:0 andLines:NULL];
		info.nLines = 0;
		info.numColumns = 1;
		commit.lineInfo = info;
	}

	cell.objectValue = commit;
	return cell;
}

- (void)testTheSubjectSitsOnTheRowCentre
{
	PBGitRevisionCell *cell = [self cellWithRefs:@[ @"refs/heads/master" ] graphLine:YES];

	[cell layout];

	XCTAssertEqualWithAccuracy(NSMidY(cell.textField.frame), NSMidY(cell.bounds), 0.5,
							   @"the subject is not on the row's centre line");
}

- (void)testTheSubjectSitsOnTheRowCentreWithoutAGraphLine
{
	PBGitRevisionCell *cell = [self cellWithRefs:@[] graphLine:NO];

	[cell layout];

	XCTAssertEqualWithAccuracy(NSMidY(cell.textField.frame), NSMidY(cell.bounds), 0.5,
							   @"a commit with no graph line leaves the subject where the nib put it");
}

- (void)testTheSubjectStaysCentredWhenTheHeightsDifferByAnOddAmount
{
	PBGitRevisionCell *cell = [self cellWithRefs:@[] graphLine:NO];
	cell.frame = NSMakeRect(0, 0, 400, kRowHeight + 1);

	[cell layout];

	XCTAssertEqualWithAccuracy(NSMidY(cell.textField.frame), NSMidY(cell.bounds), 0.5,
							   @"an odd difference between the row and the text is not centred");
	XCTAssertTrue(NSEqualRects(cell.textField.frame,
							   [cell backingAlignedRect:cell.textField.frame options:NSAlignAllEdgesNearest]),
				  @"the subject is off the pixel grid, which renders blurred at 1x");
}

- (void)testTheRefLabelsSitOnTheRowCentre
{
	NSArray *names = @[ @"refs/heads/master", @"refs/remotes/origin/master" ];
	PBGitRevisionCell *cell = [self cellWithRefs:names graphLine:YES];

	NSArray<NSValue *> *rects = [cell rectsForRefsinRect:cell.bounds];
	XCTAssertEqual(rects.count, names.count, @"the cell did not lay every ref out");

	for (NSValue *value in rects) {
		XCTAssertEqualWithAccuracy(NSMidY(value.rectValue), NSMidY(cell.bounds), 0.5,
								   @"a ref label is not on the row's centre line");
	}
}

- (void)testARefLabelCapsuleStaysTheSizeOfItsText
{
	PBGitRevisionCell *cell = [self cellWithRefs:@[ @"refs/heads/master" ] graphLine:YES];

	NSRect capsule = [cell rectsForRefsinRect:cell.bounds].firstObject.rectValue;
	NSSize text = [@"master" sizeWithAttributes:[cell attributesForRefLabel]];

	XCTAssertEqualWithAccuracy(capsule.size.height, text.height, 0.01,
							   @"growing the capsule keeps the air above the glyphs and only adds more");
}

- (void)testARefLabelsTextIsLiftedInsideItsCapsule
{
	PBGitRevisionCell *cell = [self cellWithRefs:@[ @"refs/heads/master" ] graphLine:YES];

	NSRect capsule = [cell rectsForRefsinRect:cell.bounds].firstObject.rectValue;
	NSRect text = [cell rectForRefLabelText:@"master" inRect:capsule];

	XCTAssertEqualWithAccuracy(text.size.height,
							   [@"master" sizeWithAttributes:[cell attributesForRefLabel]].height, 0.01,
							   @"the text is not drawn into its own line box");
	XCTAssertLessThan(NSMinY(text), NSMinY(capsule),
					  @"the text was not lifted, so a name in lowercase still reads low in its capsule");
}

- (void)testARefLabelLeavesRoomBelowADescender
{
	PBGitRevisionCell *cell = [self cellWithRefs:@[ @"refs/remotes/origin/master" ] graphLine:YES];

	NSRect capsule = [cell rectsForRefsinRect:cell.bounds].firstObject.rectValue;
	NSRect text = [cell rectForRefLabelText:@"origin/master" inRect:capsule];

	XCTAssertGreaterThan(NSMaxY(capsule), NSMaxY(text),
						 @"a descender still reaches the capsule's border with nothing under it");
}

- (void)testRefLabelsAtTheExactRightEdgeFit
{
	PBGitRevisionCell *cell = [self cellWithRefs:@[ @"refs/heads/short" ] graphLine:NO];
	NSSize size = [@"short" sizeWithAttributes:[cell attributesForRefLabel]];
	NSRect bounds = NSMakeRect(0, 0, size.width + 8, kRowHeight);
	NSArray<NSValue *> *rects = [cell rectsForRefsinRect:bounds];
	XCTAssertEqual(rects.count, 1u);
	XCTAssertEqualWithAccuracy(NSMaxX(rects.firstObject.rectValue), NSMaxX(bounds), 0.001);
}

- (void)testAnOversizedRefDoesNotPreventALaterShortRefFromFitting
{
	PBGitRevisionCell *cell = [self cellWithRefs:@[ @"refs/heads/an-extremely-long-branch-name", @"refs/heads/a" ] graphLine:NO];
	NSSize size = [@"a" sizeWithAttributes:[cell attributesForRefLabel]];
	NSRect bounds = NSMakeRect(0, 0, size.width + 8, kRowHeight);
	NSArray<NSValue *> *rects = [cell rectsForRefsinRect:bounds];
	XCTAssertEqual(rects.count, 1u);
	XCTAssertEqualWithAccuracy(rects.firstObject.rectValue.size.width, size.width + 8, 0.001);
}

- (void)testRefLabelOriginAndVerticalCenterUseTheOriginalBounds
{
	PBGitRevisionCell *cell = [self cellWithRefs:@[ @"refs/heads/a" ] graphLine:NO];
	NSRect bounds = NSMakeRect(2.6, 3.25, 100, 25);
	NSRect label = [cell rectsForRefsinRect:bounds].firstObject.rectValue;
	XCTAssertEqualWithAccuracy(label.origin.x, 3, 0.001);
	XCTAssertEqualWithAccuracy(NSMidY(label), NSMidY(bounds), 0.001);
}

@end
