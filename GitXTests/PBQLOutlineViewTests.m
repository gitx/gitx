#import <XCTest/XCTest.h>

#import "PBQLOutlineView.h"

@interface PBQLOutlineView (Testing)
- (BOOL)outlineView:(NSOutlineView *)outlineView writeItems:(NSArray *)items toPasteboard:(NSPasteboard *)pasteboard;
- (NSArray *)outlineView:(NSOutlineView *)outlineView namesOfPromisedFilesDroppedAtDestination:(NSURL *)destination forDraggedItems:(NSArray *)items;
- (BOOL)outlineView:(NSOutlineView *)outlineView isItemExpandable:(id)item;
- (NSInteger)outlineView:(NSOutlineView *)outlineView numberOfChildrenOfItem:(id)item;
- (id)outlineView:(NSOutlineView *)outlineView child:(NSInteger)index ofItem:(id)item;
- (id)outlineView:(NSOutlineView *)outlineView objectValueForTableColumn:(NSTableColumn *)column byItem:(id)item;
@end

@interface PBOutlineTestTree : NSObject
@property (nonatomic, copy) NSString *path;
@property (nonatomic, copy) NSString *savedFolder;
- (void)saveToFolder:(NSString *)folder;
@end
@implementation PBOutlineTestTree
- (void)saveToFolder:(NSString *)folder
{
	self.savedFolder = folder;
}
@end

@interface PBOutlineTestNode : NSObject
@property (nonatomic, strong) PBOutlineTestTree *representedObject;
@end
@implementation PBOutlineTestNode
@end

@interface PBOutlineTestController : PBGitHistoryController
@property NSUInteger toggles;
@property (nonatomic, strong) id lastSender;
@property (nonatomic, strong) NSMenu *testMenu;
@end
@implementation PBOutlineTestController
- (void)toggleQLPreviewPanel:(id)sender
{
	self.toggles++;
	self.lastSender = sender;
}
- (NSMenu *)contextMenuForTreeView
{
	return self.testMenu;
}
@end

@interface PBOutlineViewProbe : PBQLOutlineView
@property NSInteger testRow;
@property (nonatomic, copy) NSIndexSet *testSelection;
@property NSUInteger selectionChanges;
@end
@implementation PBOutlineViewProbe
- (NSInteger)rowAtPoint:(NSPoint)point
{
	return self.testRow;
}
- (NSIndexSet *)selectedRowIndexes
{
	return self.testSelection;
}
- (void)selectRowIndexes:(NSIndexSet *)indexes byExtendingSelection:(BOOL)extend
{
	self.selectionChanges++;
	self.testSelection = indexes;
}
@end

@interface PBQLOutlineViewTests : XCTestCase
@end

@implementation PBQLOutlineViewTests

- (NSEvent *)eventWithType:(NSEventType)type
{
	return [NSEvent mouseEventWithType:type location:NSMakePoint(10, 10) modifierFlags:0 timestamp:0 windowNumber:0 context:nil eventNumber:0 clickCount:1 pressure:1];
}

- (void)testSpaceTogglesQuickLook
{
	PBQLOutlineView *view = [[PBQLOutlineView alloc] initWithFrame:NSZeroRect];
	PBOutlineTestController *controller = [[PBOutlineTestController alloc] initWithNibName:nil bundle:nil];
	[view setValue:controller forKey:@"controller"];
	NSEvent *event = [NSEvent keyEventWithType:NSEventTypeKeyDown location:NSZeroPoint modifierFlags:0 timestamp:0 windowNumber:0 context:nil characters:@" " charactersIgnoringModifiers:@" " isARepeat:NO keyCode:49];
	[view keyDown:event];
	XCTAssertEqual(controller.toggles, 1u);
	XCTAssertEqual(controller.lastSender, view);
}

- (void)testContextMenuSelectsOnlyAnUnselectedClickedRow
{
	PBOutlineViewProbe *view = [[PBOutlineViewProbe alloc] initWithFrame:NSMakeRect(0, 0, 100, 100)];
	PBOutlineTestController *controller = [[PBOutlineTestController alloc] initWithNibName:nil bundle:nil];
	controller.testMenu = [[NSMenu alloc] initWithTitle:@"Menu"];
	[view setValue:controller forKey:@"controller"];
	view.testSelection = [NSIndexSet indexSetWithIndex:2];
	view.testRow = 2;
	XCTAssertEqual([view menuForEvent:[self eventWithType:NSEventTypeRightMouseDown]], controller.testMenu);
	XCTAssertEqual(view.selectionChanges, 0u);
	view.testRow = 3;
	XCTAssertEqual([view menuForEvent:[self eventWithType:NSEventTypeRightMouseDown]], controller.testMenu);
	XCTAssertEqualObjects(view.testSelection, [NSIndexSet indexSetWithIndex:3]);
	XCTAssertEqual(view.selectionChanges, 1u);
}

- (void)testPromisedFilesUseExtensionsAndSaveEachPath
{
	PBQLOutlineView *view = [[PBQLOutlineView alloc] initWithFrame:NSZeroRect];
	PBOutlineTestTree *first = [PBOutlineTestTree new];
	first.path = @"folder/readme.txt";
	PBOutlineTestTree *second = [PBOutlineTestTree new];
	second.path = @"Makefile";
	PBOutlineTestNode *one = [PBOutlineTestNode new];
	one.representedObject = first;
	PBOutlineTestNode *two = [PBOutlineTestNode new];
	two.representedObject = second;
	NSArray *items = @[ one, two ];
	NSPasteboard *pasteboard = [NSPasteboard pasteboardWithUniqueName];
	XCTAssertTrue([view outlineView:view writeItems:items toPasteboard:pasteboard]);
	NSArray *extensions = @[ @"txt", @"" ];
	XCTAssertEqualObjects([pasteboard propertyListForType:NSFilesPromisePboardType], extensions);
	NSURL *destination = [NSURL fileURLWithPath:@"/tmp/example"];
	NSArray *names = [view outlineView:view namesOfPromisedFilesDroppedAtDestination:destination forDraggedItems:items];
	NSArray *expected = @[ @"folder/readme.txt", @"Makefile" ];
	XCTAssertEqualObjects(names, expected);
	XCTAssertEqualObjects(first.savedFolder, destination.path);
	XCTAssertEqualObjects(second.savedFolder, destination.path);
	[pasteboard releaseGlobally];
}

- (void)testRightClickOutsideRows
{
	PBOutlineViewProbe *view = [[PBOutlineViewProbe alloc] initWithFrame:NSMakeRect(0, 0, 100, 100)];
	PBOutlineTestController *controller = [[PBOutlineTestController alloc] initWithNibName:nil bundle:nil];
	controller.testMenu = [[NSMenu alloc] initWithTitle:@""];
	[view setValue:controller forKey:@"controller"];
	view.testSelection = [NSIndexSet indexSet];
	view.testRow = -1;
	XCTAssertEqual([view menuForEvent:[self eventWithType:NSEventTypeRightMouseDown]], controller.testMenu);
	XCTAssertEqual(view.selectionChanges, 1u);
	XCTAssertEqual(view.testSelection.count, 1u);
	XCTAssertEqual(view.testSelection.firstIndex, NSUIntegerMax);
}

- (void)testDecodedViewRegistersItselfAndEmptyDataSource
{
	PBQLOutlineView *view = [[PBQLOutlineView alloc] initWithFrame:NSMakeRect(0, 0, 100, 100)];
	NSData *data = [NSKeyedArchiver archivedDataWithRootObject:view requiringSecureCoding:NO error:NULL];
	NSKeyedUnarchiver *unarchiver = [[NSKeyedUnarchiver alloc] initForReadingFromData:data error:NULL];
	unarchiver.requiresSecureCoding = NO;
	PBQLOutlineView *decoded = [unarchiver decodeObjectForKey:NSKeyedArchiveRootObjectKey];
	[unarchiver finishDecoding];
	XCTAssertEqual(decoded.dataSource, decoded);
	XCTAssertTrue([decoded.registeredDraggedTypes containsObject:NSFilesPromisePboardType]);
	XCTAssertEqual([decoded draggingSession:nil sourceOperationMaskForDraggingContext:NSDraggingContextOutsideApplication], NSDragOperationCopy);
	XCTAssertFalse([decoded outlineView:decoded isItemExpandable:self]);
	XCTAssertEqual([decoded outlineView:decoded numberOfChildrenOfItem:nil], 0);
	XCTAssertNil([decoded outlineView:decoded child:0 ofItem:self]);
	XCTAssertNil([decoded outlineView:decoded objectValueForTableColumn:nil byItem:self]);
}

@end
