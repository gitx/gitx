#import <XCTest/XCTest.h>

#import "PBHistorySearchMode.h"
#import "PBHistorySearchController.h"
#import "PBGitHistoryController.h"

@interface PBSearchRowProbe : NSObject
@property NSInteger selectedRow;
@end
@implementation PBSearchRowProbe
@end

@interface PBSearchHistoryProbe : NSObject
@property (nonatomic, strong) PBSearchRowProbe *commitList;
@end
@implementation PBSearchHistoryProbe
@end

@interface PBSearchSelectionProbe : PBHistorySearchController
@property (nonatomic, strong) NSMutableArray<NSNumber *> *selectedIndexes;
@property (nonatomic, strong) NSMutableArray<NSNumber *> *rewindDirections;
@end
@implementation PBSearchSelectionProbe
- (void)selectIndex:(NSUInteger)index { [self.selectedIndexes addObject:@(index)]; }
- (void)showSearchRewindPanelReverse:(BOOL)reverse { [self.rewindDirections addObject:@(reverse)]; }
@end

@interface PBSearchActionProbe : PBHistorySearchController
@property PBHistorySearchMode mode;
@property NSUInteger basicSearches;
@property NSUInteger backgroundSearches;
@property NSUInteger nextSelections;
@property NSUInteger previousSelections;
@end
@implementation PBSearchActionProbe
- (PBHistorySearchMode)searchMode { return self.mode; }
- (void)setSearchMode:(PBHistorySearchMode)mode { self.mode = mode; }
- (void)startBasicSearch { self.basicSearches++; }
- (void)startBackgroundSearch { self.backgroundSearches++; }
- (void)selectNextResult { self.nextSelections++; }
- (void)selectPreviousResult { self.previousSelections++; }
@end

@interface PBSearchSenderProbe : NSObject
@property NSInteger tag;
@property NSInteger selectedSegment;
@end
@implementation PBSearchSenderProbe
@end

@interface PBSearchFieldProbe : NSObject
@property (nonatomic, strong) NSString *stringValue;
@property (nonatomic, strong) id clickSender;
@property NSUInteger clickCount;
@end
@implementation PBSearchFieldProbe
- (void)performClick:(id)sender
{
	self.clickSender = sender;
	self.clickCount++;
}
@end

@interface PBHistorySearchModeTests : XCTestCase
@end

@implementation PBHistorySearchModeTests

- (void)testValidSearchModesArePreserved
{
	for (NSInteger mode = PBHistorySearchModeBasic; mode < PBHistorySearchModeMax; mode++)
		XCTAssertEqual(PBSearchModeForInteger(mode), mode);
}

- (void)testInvalidSearchModesFallBackToBasic
{
	NSArray<NSNumber *> *invalidModes = @[ @(NSIntegerMin), @(-1), @(0), @(PBHistorySearchModeMax), @(NSIntegerMax) ];
	for (NSNumber *mode in invalidModes)
		XCTAssertEqual(PBSearchModeForInteger(mode.integerValue), PBHistorySearchModeBasic);
}

- (void)testSelectionMovesAndWrapsThroughResultIndexes
{
	PBSearchSelectionProbe *controller = [PBSearchSelectionProbe new];
	controller.selectedIndexes = [NSMutableArray array];
	controller.rewindDirections = [NSMutableArray array];
	PBSearchHistoryProbe *history = [PBSearchHistoryProbe new];
	history.commitList = [PBSearchRowProbe new];
	controller.historyController = (PBGitHistoryController *)history;
	NSMutableIndexSet *results = [NSMutableIndexSet indexSet];
	[results addIndex:2];
	[results addIndex:5];
	[results addIndex:8];
	[controller setValue:results forKey:@"results"];

	XCTAssertTrue([controller hasSearchResults]);
	XCTAssertTrue([controller isRowInSearchResults:5]);
	XCTAssertFalse([controller isRowInSearchResults:4]);
	XCTAssertFalse([controller isRowInSearchResults:-1]);
	history.commitList.selectedRow = 2;
	[controller selectNextResult];
	XCTAssertEqualObjects(controller.selectedIndexes.lastObject, @5);
	XCTAssertEqual(controller.rewindDirections.count, 0u);
	history.commitList.selectedRow = 8;
	[controller selectNextResult];
	XCTAssertEqualObjects(controller.selectedIndexes.lastObject, @2);
	XCTAssertEqualObjects(controller.rewindDirections.lastObject, @NO);
	history.commitList.selectedRow = 2;
	[controller selectPreviousResult];
	XCTAssertEqualObjects(controller.selectedIndexes.lastObject, @8);
	XCTAssertEqualObjects(controller.rewindDirections.lastObject, @YES);
	history.commitList.selectedRow = NSNotFound;
	[controller selectPreviousResult];
	XCTAssertEqualObjects(controller.selectedIndexes.lastObject, @2);
	XCTAssertEqual(controller.rewindDirections.count, 2u);
	history.commitList.selectedRow = -1;
	[controller selectNextResult];
	XCTAssertEqualObjects(controller.selectedIndexes.lastObject, @2);
	XCTAssertEqual(controller.rewindDirections.count, 2u);
	[controller setValue:nil forKey:@"results"];
	[controller selectNextResult];
	XCTAssertFalse([controller hasSearchResults]);
	XCTAssertEqual(controller.selectedIndexes.count, 5u);
}

- (void)testSearchActionsPreserveModesAndSenderBehavior
{
	PBSearchActionProbe *controller = [PBSearchActionProbe new];
	PBSearchSenderProbe *sender = [PBSearchSenderProbe new];
	sender.tag = PBHistorySearchModeRegex;
	[controller selectSearchMode:sender];
	XCTAssertEqual(controller.mode, PBHistorySearchModeRegex);
	XCTAssertEqual(controller.backgroundSearches, 1u);
	sender.tag = NSIntegerMax;
	[controller selectSearchMode:sender];
	XCTAssertEqual(controller.mode, PBHistorySearchModeBasic);
	XCTAssertEqual(controller.basicSearches, 1u);
	[controller stepperPressed:nil];
	sender.selectedSegment = -1;
	[controller stepperPressed:sender];
	XCTAssertEqual(controller.previousSelections, 1u);
	XCTAssertEqual(controller.nextSelections, 1u);
}

- (void)testSettingHistorySearchOnlyClicksForNonemptyInput
{
	PBSearchActionProbe *controller = [PBSearchActionProbe new];
	PBSearchFieldProbe *field = [PBSearchFieldProbe new];
	controller.searchField = (NSSearchField *)field;
	[controller setHistorySearch:nil mode:PBHistorySearchModeRaw];
	[controller setHistorySearch:@"" mode:PBHistorySearchModeRaw];
	XCTAssertEqual(field.clickCount, 0u);
	unichar characters[] = { 'x', 0xD800 };
	NSString *query = [NSString stringWithCharacters:characters length:2];
	[controller setHistorySearch:query mode:PBHistorySearchModeRaw];
	XCTAssertEqual(controller.mode, PBHistorySearchModeRaw);
	XCTAssertEqual(field.stringValue, query);
	XCTAssertEqual(field.clickSender, controller);
	XCTAssertEqual(field.clickCount, 1u);
	[controller setHistorySearch:query mode:(PBHistorySearchMode)NSIntegerMax];
	XCTAssertEqual(controller.mode, NSIntegerMax);
	XCTAssertEqual(field.clickCount, 2u);
}

@end
