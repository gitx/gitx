//
//  NSOutlineViewExtTests.m
//  GitXTests
//

#import <XCTest/XCTest.h>

#import "NSOutlineViewExt.h"

@interface PBOutlineViewTestItem : NSObject
@property (nonatomic, strong, nullable) PBOutlineViewTestItem *parent;
@end

@implementation PBOutlineViewTestItem
@end

@interface PBTrackingOutlineView : NSOutlineView
@property (nonatomic, strong) NSMutableArray *expandedItems;
@end

@implementation PBTrackingOutlineView

- (instancetype)init
{
	self = [super initWithFrame:NSZeroRect];
	if (self) {
		_expandedItems = [NSMutableArray array];
	}
	return self;
}

- (void)expandItem:(id)item
{
	[self.expandedItems addObject:item];
}

@end

@interface NSOutlineViewExtTests : XCTestCase
@end

@implementation NSOutlineViewExtTests

- (void)testExpandsTheItemAndItsAncestorsFromRootToLeaf
{
	PBOutlineViewTestItem *root = [[PBOutlineViewTestItem alloc] init];
	PBOutlineViewTestItem *child = [[PBOutlineViewTestItem alloc] init];
	child.parent = root;
	PBOutlineViewTestItem *leaf = [[PBOutlineViewTestItem alloc] init];
	leaf.parent = child;
	PBTrackingOutlineView *outlineView = [[PBTrackingOutlineView alloc] init];

	[outlineView PBExpandItem:leaf expandParents:YES];

	XCTAssertEqualObjects(outlineView.expandedItems, (@[ root, child, leaf ]));
}

- (void)testNilItemDoesNotExpandAnything
{
	PBTrackingOutlineView *outlineView = [[PBTrackingOutlineView alloc] init];

	[outlineView PBExpandItem:nil expandParents:YES];

	XCTAssertEqual(outlineView.expandedItems.count, 0u);
}

@end
