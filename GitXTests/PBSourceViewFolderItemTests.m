#import <XCTest/XCTest.h>

#import "PBSourceViewFolderItem.h"

@interface PBFolderItemTestSubclass : PBSourceViewFolderItem
@end

@implementation PBFolderItemTestSubclass
@end

@interface PBSourceViewFolderItemTests : XCTestCase
@end

@implementation PBSourceViewFolderItemTests

- (void)testFactoryPreservesTitleAndSubclass
{
	PBSourceViewFolderItem *item = [PBFolderItemTestSubclass folderItemWithTitle:@"feature"];

	XCTAssertTrue([item isKindOfClass:PBFolderItemTestSubclass.class]);
	XCTAssertEqualObjects(item.title, @"feature");
}

- (void)testIconTracksExpansion
{
	PBSourceViewFolderItem *item = [PBSourceViewFolderItem folderItemWithTitle:@"feature"];
	item.expanded = NO;
	XCTAssertEqualObjects(item.iconName, @"FolderClosedTemplate");

	item.expanded = YES;
	XCTAssertEqualObjects(item.iconName, @"FolderTemplate");
}

@end
