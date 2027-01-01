#import <XCTest/XCTest.h>
#import <ObjectiveGit/ObjectiveGit.h>

#import "PBGitRevList.h"
#import "PBGitRevSpecifier.h"

@interface PBGitRevList (ParameterTests)
- (void)setupEnumerator:(GTEnumerator *)enumerator forRevspec:(PBGitRevSpecifier *)rev;
@end

@interface PBRevListParameterObject : NSObject
@property (nonatomic, copy) NSString *SHA;
@end
@implementation PBRevListParameterObject
@end

@interface PBRevListParameterRepository : NSObject
@property (nonatomic, strong) NSMutableArray<NSString *> *lookups;
@end
@implementation PBRevListParameterRepository
- (NSArray *)referenceNamesWithError:(NSError **)error
{
	return @[ @"refs/heads/main", @"refs/remotes/origin/main", @"refs/tags/v1", @"refs/other/ignored" ];
}
- (id)lookUpObjectByRevParse:(NSString *)parameter error:(NSError **)error
{
	[self.lookups addObject:parameter];
	PBRevListParameterObject *object = [PBRevListParameterObject new];
	object.SHA = parameter;
	return object;
}
@end

@interface PBRevListParameterEnumerator : NSObject
@property (nonatomic, strong) PBRevListParameterRepository *repository;
@property (nonatomic, strong) NSMutableArray<NSString *> *pushedRefs;
@property (nonatomic, strong) NSMutableArray<NSString *> *pushedSHAs;
@end
@implementation PBRevListParameterEnumerator
- (void)resetWithOptions:(GTEnumeratorOptions)options
{
}
- (BOOL)pushReferenceName:(NSString *)name error:(NSError **)error
{
	[self.pushedRefs addObject:name];
	return YES;
}
- (BOOL)pushSHA:(NSString *)sha error:(NSError **)error
{
	[self.pushedSHAs addObject:sha];
	return YES;
}
@end

@interface PBRevListParameterSpecifier : NSObject
@property (nonatomic, copy) NSArray *parameters;
@end
@implementation PBRevListParameterSpecifier
- (BOOL)isSimpleRef
{
	return NO;
}
@end

@interface PBGitRevListParameterTests : XCTestCase
@end
@implementation PBGitRevListParameterTests

- (PBRevListParameterEnumerator *)enumeratorForParameters:(NSArray *)parameters
{
	PBRevListParameterRepository *repository = [PBRevListParameterRepository new];
	repository.lookups = [NSMutableArray array];
	PBRevListParameterEnumerator *enumerator = [PBRevListParameterEnumerator new];
	enumerator.repository = repository;
	enumerator.pushedRefs = [NSMutableArray array];
	enumerator.pushedSHAs = [NSMutableArray array];
	PBRevListParameterSpecifier *specifier = [PBRevListParameterSpecifier new];
	specifier.parameters = parameters;
	PBGitRevList *revList = [[PBGitRevList alloc] initWithRepository:nil rev:nil shouldGraph:NO];
	[revList setupEnumerator:(GTEnumerator *)(id)enumerator forRevspec:(PBGitRevSpecifier *)(id)specifier];
	return enumerator;
}

- (void)testRequestedRefKindsAreSelectedAndOtherParametersRemain
{
	PBRevListParameterEnumerator *enumerator = [self enumeratorForParameters:@[ @"--branches", @"custom", @"--tags" ]];
	XCTAssertEqualObjects(enumerator.pushedRefs, (@[ @"refs/heads/main", @"refs/tags/v1" ]));
	XCTAssertEqualObjects(enumerator.repository.lookups, (@[ @"custom" ]));
	XCTAssertEqualObjects(enumerator.pushedSHAs, (@[ @"custom" ]));
}

- (void)testOnlyTheFirstOccurrenceOfAFlagIsConsumed
{
	PBRevListParameterEnumerator *enumerator = [self enumeratorForParameters:@[ @"--remotes", @"--remotes" ]];
	XCTAssertEqualObjects(enumerator.pushedRefs, (@[ @"refs/remotes/origin/main" ]));
	XCTAssertEqualObjects(enumerator.repository.lookups, (@[ @"--remotes" ]));
}

- (void)testNilParametersRetainObjectiveCMessageSemantics
{
	PBRevListParameterEnumerator *enumerator = [self enumeratorForParameters:nil];
	XCTAssertEqualObjects(enumerator.pushedRefs, (@[ @"refs/heads/main", @"refs/remotes/origin/main", @"refs/tags/v1" ]));
}

- (void)testEmptyParametersDoNotSelectAnyRefs
{
	PBRevListParameterEnumerator *enumerator = [self enumeratorForParameters:@[]];
	XCTAssertEqual(enumerator.pushedRefs.count, 0u);
}

@end
