//
//  PBUnsortableTableHeaderTests.m
//  GitXTests
//

#import <XCTest/XCTest.h>

#import "PBUnsortableTableHeader.h"

@interface PBUnsortableTableHeader (Testing)
- (BOOL)handleClickOnColumn:(NSInteger)column;
@end

@interface PBTrackingArrayController : NSArrayController
@property (nonatomic) NSUInteger rearrangeCount;
@end

@implementation PBTrackingArrayController
- (void)rearrangeObjects
{
	self.rearrangeCount++;
	[super rearrangeObjects];
}
@end

@interface PBUnsortableTableHeaderTests : XCTestCase
@end

@implementation PBUnsortableTableHeaderTests

- (void)testTheThirdClickResetsSortingAndRearrangesObjects
{
	PBUnsortableTableHeader *header = [[PBUnsortableTableHeader alloc] initWithFrame:NSMakeRect(0, 0, 200, 24)];

	PBTrackingArrayController *controller = [[PBTrackingArrayController alloc] init];
	controller.content = @[ @{ @"name" : @"commit" } ];
	controller.sortDescriptors = @[[NSSortDescriptor sortDescriptorWithKey:@"name" ascending:YES]];
	header.controller = controller;

	XCTAssertFalse([header handleClickOnColumn:0]);
	XCTAssertFalse([header handleClickOnColumn:0]);
	XCTAssertEqual(controller.sortDescriptors.count, 1u);
	XCTAssertEqual(controller.rearrangeCount, 0u);

	XCTAssertTrue([header handleClickOnColumn:0]);
	XCTAssertEqual(controller.sortDescriptors.count, 0u);
	XCTAssertEqual(controller.rearrangeCount, 1u);
}

- (void)testClickingAnotherColumnRestartsTheClickSequence
{
	PBUnsortableTableHeader *header = [[PBUnsortableTableHeader alloc] initWithFrame:NSMakeRect(0, 0, 200, 24)];

	PBTrackingArrayController *controller = [[PBTrackingArrayController alloc] init];
	controller.sortDescriptors = @[[NSSortDescriptor sortDescriptorWithKey:@"name" ascending:YES]];
	header.controller = controller;

	XCTAssertFalse([header handleClickOnColumn:0]);
	XCTAssertFalse([header handleClickOnColumn:0]);
	XCTAssertFalse([header handleClickOnColumn:1]);
	XCTAssertFalse([header handleClickOnColumn:1]);

	XCTAssertEqual(controller.sortDescriptors.count, 1u);
	XCTAssertEqual(controller.rearrangeCount, 0u);

	XCTAssertTrue([header handleClickOnColumn:1]);
	XCTAssertEqual(controller.sortDescriptors.count, 0u);
	XCTAssertEqual(controller.rearrangeCount, 1u);
}

@end
