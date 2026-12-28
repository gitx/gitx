#import <XCTest/XCTest.h>

#import "PBSourceViewStageItem.h"

@interface PBStageItemTestSubclass : PBSourceViewStageItem
@end

@implementation PBStageItemTestSubclass

+ (instancetype)itemWithTitle:(NSString *)title
{
	return [super itemWithTitle:@"wrong"];
}

@end

@interface PBSourceViewStageItemTests : XCTestCase
@end

@implementation PBSourceViewStageItemTests

- (void)testFactoryCreatesStageItem
{
	PBSourceViewStageItem *item = [PBSourceViewStageItem stageItem];
	XCTAssertEqualObjects(item.title, @"Stage");
	XCTAssertEqualObjects(item.iconName, @"StageTemplate");
	XCTAssertNil(item.revSpecifier);
}

- (void)testFactoryConstructsSubclassDirectly
{
	PBSourceViewStageItem *item = [PBStageItemTestSubclass stageItem];
	XCTAssertTrue([item isKindOfClass:PBStageItemTestSubclass.class]);
	XCTAssertEqualObjects(item.title, @"Stage");
}

@end
