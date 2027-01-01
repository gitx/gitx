#import <XCTest/XCTest.h>

#import "PBSourceViewOtherRevItem.h"
#import "PBGitRevSpecifier.h"

@interface PBOtherRevItemTestSubclass : PBSourceViewOtherRevItem
@end

@implementation PBOtherRevItemTestSubclass
@end

@interface PBSourceViewOtherRevItemTests : XCTestCase
@end

@implementation PBSourceViewOtherRevItemTests

- (void)testFactoryUsesSpecifierTitleAndIcon
{
	PBGitRevSpecifier *spec = [[PBGitRevSpecifier alloc] initWithParameters:@[ @"--branches", @"HEAD" ]
																description:@"My revisions"];
	PBSourceViewOtherRevItem *item = [PBSourceViewOtherRevItem otherItemWithRevSpec:spec];

	XCTAssertEqualObjects(item.title, spec.title);
	XCTAssertEqualObjects(item.iconName, @"BranchTemplate");
	XCTAssertEqualObjects(item.revSpecifier, spec);
}

- (void)testGenericFactoryCreatesOtherRevisionItem
{
	PBGitRevSpecifier *spec = [[PBGitRevSpecifier alloc] initWithParameters:@[ @"--branches", @"HEAD" ]];
	PBSourceViewItem *item = [PBSourceViewItem itemWithRevSpec:spec];

	XCTAssertTrue([item isKindOfClass:PBSourceViewOtherRevItem.class]);
	XCTAssertEqualObjects(item.title, spec.title);
}

- (void)testFactoryPreservesSubclass
{
	PBGitRevSpecifier *spec = [[PBGitRevSpecifier alloc] initWithParameters:@[ @"HEAD" ]];
	PBSourceViewOtherRevItem *item = [PBOtherRevItemTestSubclass otherItemWithRevSpec:spec];

	XCTAssertTrue([item isKindOfClass:PBOtherRevItemTestSubclass.class]);
	XCTAssertEqualObjects(item.title, spec.title);
}

@end
