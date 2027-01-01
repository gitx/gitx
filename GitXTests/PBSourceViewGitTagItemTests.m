#import <XCTest/XCTest.h>

#import "PBSourceViewGitTagItem.h"
#import "PBGitRevSpecifier.h"
#import "PBGitRef.h"

@interface PBTagItemTestSubclass : PBSourceViewGitTagItem
@end

@implementation PBTagItemTestSubclass
@end

@interface PBSourceViewGitTagItemTests : XCTestCase
@end

@implementation PBSourceViewGitTagItemTests

- (void)testTagFactoryUsesLastPathComponentAndRetainsSpecifier
{
	PBGitRevSpecifier *spec = [[PBGitRevSpecifier alloc] initWithParameters:@[ @"refs/tags/release/v1" ]
																description:@"release/v1"];
	PBSourceViewGitTagItem *item = [PBSourceViewGitTagItem tagItemWithRevSpec:spec];

	XCTAssertEqualObjects(item.title, @"v1");
	XCTAssertEqualObjects(item.iconName, @"TagTemplate");
	XCTAssertEqualObjects(item.revSpecifier, spec);
}

- (void)testGenericFactoryCreatesTagItem
{
	PBGitRef *ref = [PBGitRef refFromString:@"refs/tags/v1"];
	PBGitRevSpecifier *spec = [[PBGitRevSpecifier alloc] initWithRef:ref];
	PBSourceViewItem *item = [PBSourceViewItem itemWithRevSpec:spec];

	XCTAssertTrue([item isKindOfClass:PBSourceViewGitTagItem.class]);
	XCTAssertEqualObjects(item.title, @"v1");
}

- (void)testFactoryPreservesSubclass
{
	PBGitRevSpecifier *spec = [[PBGitRevSpecifier alloc] initWithParameters:@[ @"v1" ]];
	PBSourceViewGitTagItem *item = [PBTagItemTestSubclass tagItemWithRevSpec:spec];

	XCTAssertTrue([item isKindOfClass:PBTagItemTestSubclass.class]);
}

@end
