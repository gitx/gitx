//
//  PBGitRevSpecifierTests.m
//  GitXTests
//
//  Characterization tests pinning the behavior of PBGitRevSpecifier before its
//  implementation moves to Swift. They must keep passing after the migration.
//

#import <XCTest/XCTest.h>
#import "PBGitRevSpecifier.h"
#import "PBGitRef.h"

@interface PBGitRevSpecifierTests : XCTestCase
@end

@implementation PBGitRevSpecifierTests

#pragma mark Initialization

- (void)testParametersAndDescriptionAreStoredAsHandedIn
{
	NSArray *parameters = @[@"--branches", @"HEAD"];
	PBGitRevSpecifier *spec = [[PBGitRevSpecifier alloc] initWithParameters:parameters description:@"Some description"];

	XCTAssertEqualObjects(spec.parameters, parameters);
	XCTAssertEqualObjects(spec.description, @"Some description");
}

- (void)testANilDescriptionFallsBackToTheSpaceJoinedParameters
{
	PBGitRevSpecifier *spec = [[PBGitRevSpecifier alloc] initWithParameters:@[@"--branches", @"HEAD"]];

	XCTAssertEqualObjects(spec.description, @"--branches HEAD");
}

- (void)testAnEmptyParametersArrayJoinsToTheEmptyString
{
	PBGitRevSpecifier *spec = [[PBGitRevSpecifier alloc] initWithParameters:@[]];

	XCTAssertEqualObjects(spec.parameters, @[]);
	XCTAssertEqualObjects(spec.description, @"");
	XCTAssertFalse(spec.isSimpleRef);
}

- (void)testNilParametersRaisesAnInvalidArgumentException
{
	// The designated initializer asserts on nil, so the exception is part of
	// the behavior it protects.
	BOOL didThrow = NO;
	@try {
		[[PBGitRevSpecifier alloc] initWithParameters:nil description:@"desc"];
	} @catch (NSException *exception) {
		didThrow = YES;
		// NSParameterAssert raises NSInternalInconsistencyException, not the
		// NSInvalidArgumentException one might expect from the name.
		XCTAssertEqualObjects(exception.name, NSInternalInconsistencyException);
	}
	XCTAssertTrue(didThrow, @"nil parameters should raise instead of being stored");
}

- (void)testSettingTheDescriptionReplacesTheJoinedFallbackAndNilRestoresIt
{
	PBGitRevSpecifier *spec = [[PBGitRevSpecifier alloc] initWithParameters:@[@"--branches", @"HEAD"]];
	XCTAssertEqualObjects(spec.description, @"--branches HEAD");

	spec.description = @"Custom";
	XCTAssertEqualObjects(spec.description, @"Custom");

	spec.description = nil;
	XCTAssertEqualObjects(spec.description, @"--branches HEAD");
}

#pragma mark Simple-ref detection

// I believe this relates loosely to parts of git-check-ref-format.
// cf. https://www.kernel.org/pub/software/scm/git/docs/git-check-ref-format.html
- (void)assertIsSimpleRef:(NSString *)parameter expected:(BOOL)expected
{
	PBGitRevSpecifier *spec = [[PBGitRevSpecifier alloc] initWithParameters:@[parameter]];

	XCTAssertEqual(spec.isSimpleRef, expected, @"parameter %@ should be simple ref: %d", parameter, expected);
	XCTAssertEqualObjects(spec.simpleRef, expected ? parameter : nil);
}

- (void)testASinglePlainParameterIsASimpleRef
{
	[self assertIsSimpleRef:@"HEAD" expected:YES];
	[self assertIsSimpleRef:@"main" expected:YES];
	[self assertIsSimpleRef:@"refs/heads/main" expected:YES];
	[self assertIsSimpleRef:@"refs/tags/v1.0" expected:YES];
	[self assertIsSimpleRef:@"refs/remotes/origin/main" expected:YES];
}

- (void)assertIsNotASimpleRef:(NSString *)parameter
{
	[self assertIsSimpleRef:parameter expected:NO];
}

- (void)testParametersContainingGitRangeOrRevisionCharactersAreNotSimpleRefs
{
	// Each of these makes the parameter a revision expression rather than a
	// single ref name: a leading dash, whitespace, ~, ^, :, .. and @{.
	[self assertIsNotASimpleRef:@"-w"];
	[self assertIsNotASimpleRef:@"feat branch"];
	[self assertIsNotASimpleRef:@"main~1"];
	[self assertIsNotASimpleRef:@"main^2"];
	[self assertIsNotASimpleRef:@"main:file.txt"];
	[self assertIsNotASimpleRef:@"main..other"];
	[self assertIsNotASimpleRef:@"stash@{0}"];
}

- (void)testMoreThanOneParameterIsNeverASimpleRef
{
	PBGitRevSpecifier *spec = [[PBGitRevSpecifier alloc] initWithParameters:@[@"main", @"other"]];

	XCTAssertFalse(spec.isSimpleRef);
	XCTAssertNil(spec.simpleRef);
}

- (void)testRefIsOnlyAvailableForSimpleRefs
{
	PBGitRevSpecifier *simple = [[PBGitRevSpecifier alloc] initWithParameters:@[@"refs/heads/main"]];
	PBGitRef *ref = simple.ref;

	XCTAssertNotNil(ref);
	XCTAssertEqualObjects(ref.ref, @"refs/heads/main");

	PBGitRevSpecifier *complex = [[PBGitRevSpecifier alloc] initWithParameters:@[@"--branches", @"HEAD"]];
	XCTAssertNil(complex.ref);
}

#pragma mark initWithRef:

- (void)testInitWithRefUsesTheRefsNameAndShortName
{
	PBGitRef *ref = [PBGitRef refFromString:@"refs/heads/main"];
	PBGitRevSpecifier *spec = [[PBGitRevSpecifier alloc] initWithRef:ref];

	XCTAssertEqualObjects(spec.parameters, @[@"refs/heads/main"]);
	XCTAssertEqualObjects(spec.description, @"main");
	XCTAssertTrue(spec.isSimpleRef);
	XCTAssertEqualObjects(spec.simpleRef, @"refs/heads/main");
	XCTAssertEqualObjects(spec.title, @"main");
}

#pragma mark Title

- (void)testTheHeadDescriptionBecomesDetachedHead
{
	// The HEAD check runs before the simple-ref check, so even a spec whose
	// single parameter is HEAD is titled "detached HEAD".
	PBGitRevSpecifier *spec = [[PBGitRevSpecifier alloc] initWithParameters:@[@"HEAD"] description:@"HEAD"];

	XCTAssertEqualObjects(spec.title, @"detached HEAD");
}

- (void)testASimpleRefIsTitledWithItsShortName
{
	PBGitRevSpecifier *spec = [[PBGitRevSpecifier alloc] initWithParameters:@[@"refs/tags/v1.0"]];

	XCTAssertEqualObjects(spec.title, @"v1.0");
}

- (void)testATitleIsTrimmedOfTheKnownPrefixes
{
	PBGitRevSpecifier *signedSpec = [[PBGitRevSpecifier alloc] initWithParameters:@[@"-Ssecret", @"--commit"] description:@"-Ssecret"];
	XCTAssertEqualObjects(signedSpec.title, @"secret");

	PBGitRevSpecifier *headSpec = [[PBGitRevSpecifier alloc] initWithParameters:@[@"--branches", @"HEAD"] description:@"HEAD -- main"];
	XCTAssertEqualObjects(headSpec.title, @"main");

	PBGitRevSpecifier *dashSpec = [[PBGitRevSpecifier alloc] initWithParameters:@[@"--branches", @"HEAD"] description:@"-- --branches HEAD"];
	XCTAssertEqualObjects(dashSpec.title, @"--branches HEAD");
}

- (void)testTheDescriptionIsTheFallbackTitle
{
	PBGitRevSpecifier *spec = [[PBGitRevSpecifier alloc] initWithParameters:@[@"--branches", @"HEAD"] description:@"Custom"];
	XCTAssertEqualObjects(spec.title, @"Custom");

	// Without a stored description the joined parameters are the title.
	PBGitRevSpecifier *joined = [[PBGitRevSpecifier alloc] initWithParameters:@[@"--branches", @"HEAD"]];
	XCTAssertEqualObjects(joined.title, @"--branches HEAD");
}

#pragma mark Path limiter

- (void)testHasPathLimiterSpotsTheDoubleDashParameter
{
	PBGitRevSpecifier *withLimiter = [[PBGitRevSpecifier alloc] initWithParameters:@[@"log", @"--", @"file.txt"]];
	XCTAssertTrue(withLimiter.hasPathLimiter);

	PBGitRevSpecifier *withoutLimiter = [[PBGitRevSpecifier alloc] initWithParameters:@[@"log", @"--branches"]];
	XCTAssertFalse(withoutLimiter.hasPathLimiter);
}

#pragma mark Equality and hashing

- (void)testTwoSpecsOfTheSameSimpleRefAreEqual
{
	PBGitRevSpecifier *first = [[PBGitRevSpecifier alloc] initWithParameters:@[@"refs/heads/main"] description:@"main"];
	PBGitRevSpecifier *second = [[PBGitRevSpecifier alloc] initWithParameters:@[@"refs/heads/main"] description:@"something else"];

	// Simple-ref equality compares the ref only, ignoring the description.
	XCTAssertTrue([first isEqual:second]);
	XCTAssertTrue([second isEqual:first]);
	XCTAssertEqual(first.hash, second.hash);
}

- (void)testTwoComplexSpecsAreEqualWhenTheirDescriptionsMatch
{
	// The complex-spec comparison looks at the description alone, so two
	// specs with different parameters but the same description are equal.
	PBGitRevSpecifier *first = [[PBGitRevSpecifier alloc] initWithParameters:@[@"--branches", @"HEAD"] description:@"All branches"];
	PBGitRevSpecifier *second = [[PBGitRevSpecifier alloc] initWithParameters:@[@"--whatever", @"else"] description:@"All branches"];

	XCTAssertTrue([first isEqual:second]);
	XCTAssertEqual(first.hash, second.hash);
}

- (void)testAComplexSpecAndASimpleSpecAreNeverEqual
{
	PBGitRevSpecifier *simple = [[PBGitRevSpecifier alloc] initWithParameters:@[@"refs/heads/main"]];
	PBGitRevSpecifier *complex = [[PBGitRevSpecifier alloc] initWithParameters:@[@"--branches", @"HEAD"] description:@"refs/heads/main"];

	XCTAssertFalse([simple isEqual:complex]);
	XCTAssertFalse([complex isEqual:simple]);
}

- (void)testComplexSpecsWithDifferentDescriptionsAreNotEqual
{
	PBGitRevSpecifier *first = [[PBGitRevSpecifier alloc] initWithParameters:@[@"--branches", @"HEAD"] description:@"All branches"];
	PBGitRevSpecifier *second = [[PBGitRevSpecifier alloc] initWithParameters:@[@"--branches", @"HEAD"] description:@"Local branches"];

	XCTAssertFalse([first isEqual:second]);
}

- (void)testASpecIsEqualToItself
{
	PBGitRevSpecifier *spec = [[PBGitRevSpecifier alloc] initWithParameters:@[@"--branches", @"HEAD"] description:@"All branches"];

	XCTAssertTrue([spec isEqual:spec]);
}

- (void)testTheWorkingDirectoryDoesNotTakePartInEquality
{
	PBGitRevSpecifier *first = [[PBGitRevSpecifier alloc] initWithParameters:@[@"--branches", @"HEAD"] description:@"All branches"];
	PBGitRevSpecifier *second = [[PBGitRevSpecifier alloc] initWithParameters:@[@"--branches", @"HEAD"] description:@"All branches"];
	second.workingDirectory = [NSURL fileURLWithPath:@"/tmp/other"];

	XCTAssertTrue([first isEqual:second]);
	XCTAssertEqual(first.hash, second.hash);
}

- (void)testSpecsWorkAsSetMembersByRef
{
	// PBGitRepository keeps its branches in an ordered set, so hash and
	// isEqual: together decide whether the same branch is added twice.
	PBGitRevSpecifier *first = [[PBGitRevSpecifier alloc] initWithParameters:@[@"refs/heads/main"]];
	PBGitRevSpecifier *duplicate = [[PBGitRevSpecifier alloc] initWithParameters:@[@"refs/heads/main"] description:@"main"];
	PBGitRevSpecifier *other = [[PBGitRevSpecifier alloc] initWithParameters:@[@"refs/heads/other"]];

	NSMutableSet *set = [NSMutableSet set];
	[set addObject:first];
	[set addObject:other];

	XCTAssertEqual(set.count, 2u);
	[set addObject:duplicate];
	XCTAssertEqual(set.count, 2u);
	XCTAssertTrue([set containsObject:duplicate]);
}

#pragma mark Predefined branch specs

- (void)testAllBranchesRevSpec
{
	PBGitRevSpecifier *spec = [PBGitRevSpecifier allBranchesRevSpec];
	// Array literals can't go straight into the assert macros: the commas
	// inside @[...] would split the macro arguments.
	NSArray *expectedParameters = @[@"--branches", @"--remotes", @"--tags", @"--glob=refs/stash*", @"HEAD"];

	XCTAssertEqualObjects(spec.parameters, expectedParameters);
	XCTAssertEqualObjects(spec.description, @"All branches");
	XCTAssertFalse(spec.isSimpleRef);
}

- (void)testLocalBranchesRevSpec
{
	PBGitRevSpecifier *spec = [PBGitRevSpecifier localBranchesRevSpec];
	NSArray *expectedParameters = @[@"--branches", @"HEAD"];

	XCTAssertEqualObjects(spec.parameters, expectedParameters);
	XCTAssertEqualObjects(spec.description, @"Local branches");
	XCTAssertFalse(spec.isSimpleRef);
}

- (void)testIsAllBranchesRevMatchesByDescription
{
	// Equality of complex specs is description-based, so a hand-built spec
	// with the same description counts as the all-branches spec.
	PBGitRevSpecifier *sameDescription = [[PBGitRevSpecifier alloc] initWithParameters:@[@"--whatever"] description:@"All branches"];
	XCTAssertTrue([sameDescription isAllBranchesRev]);

	PBGitRevSpecifier *joinedOnly = [[PBGitRevSpecifier alloc] initWithParameters:@[@"--branches", @"--remotes", @"--tags", @"--glob=refs/stash*", @"HEAD"]];
	XCTAssertFalse([joinedOnly isAllBranchesRev]);

	XCTAssertTrue([[PBGitRevSpecifier allBranchesRevSpec] isAllBranchesRev]);
	XCTAssertFalse([[PBGitRevSpecifier allBranchesRevSpec] isLocalBranchesRev]);
	XCTAssertTrue([[PBGitRevSpecifier localBranchesRevSpec] isLocalBranchesRev]);
	XCTAssertFalse([[PBGitRevSpecifier localBranchesRevSpec] isAllBranchesRev]);
}

#pragma mark NSCoding

- (void)testArchivingRoundTripsParametersAndDescriptionButNotTheWorkingDirectory
{
	PBGitRevSpecifier *spec = [[PBGitRevSpecifier alloc] initWithParameters:@[@"--branches", @"HEAD"] description:@"All branches"];
	spec.workingDirectory = [NSURL fileURLWithPath:@"/tmp/repo"];

	NSData *data;
	@autoreleasepool {
		NSKeyedArchiver *archiver = [[NSKeyedArchiver alloc] initRequiringSecureCoding:NO];
		[archiver encodeObject:spec forKey:@"spec"];
		[archiver finishEncoding];
		data = [archiver encodedData];
	}

	PBGitRevSpecifier *restored = nil;
	@autoreleasepool {
		NSError *error = nil;
		NSKeyedUnarchiver *unarchiver = [[NSKeyedUnarchiver alloc] initForReadingFromData:data error:&error];
		XCTAssertNil(error);
		[unarchiver setRequiresSecureCoding:NO];
		restored = [unarchiver decodeObjectOfClass:[PBGitRevSpecifier class] forKey:@"spec"];
	}

	NSArray *expectedParameters = @[@"--branches", @"HEAD"];

	XCTAssertNotNil(restored);
	XCTAssertEqualObjects(restored.parameters, expectedParameters);
	XCTAssertEqualObjects(restored.description, @"All branches");
	XCTAssertFalse(restored.isSimpleRef);
	// The original never archived the working directory, so it must not come
	// back either.
	XCTAssertNil(restored.workingDirectory);
	XCTAssertTrue([restored isEqual:spec]);
}

#pragma mark NSCopying

- (void)testCopyingProducesAnEqualIndependentSpecifier
{
	PBGitRevSpecifier *spec = [[PBGitRevSpecifier alloc] initWithParameters:@[@"--branches", @"HEAD"] description:@"All branches"];
	spec.workingDirectory = [NSURL fileURLWithPath:@"/tmp/repo"];

	PBGitRevSpecifier *copy = [spec copy];

	XCTAssertTrue(copy != spec);
	XCTAssertTrue([copy isEqual:spec]);
	XCTAssertEqualObjects(copy.parameters, spec.parameters);
	XCTAssertEqualObjects(copy.description, @"All branches");
	XCTAssertEqualObjects(copy.workingDirectory, spec.workingDirectory);

	// The copy must not share mutable state with the original.
	spec.description = @"Changed";
	XCTAssertEqualObjects(copy.description, @"All branches");
}

- (void)testACopyOfASpecWithoutAStoredDescriptionKeepsTheJoinedDescription
{
	PBGitRevSpecifier *spec = [[PBGitRevSpecifier alloc] initWithParameters:@[@"--branches", @"HEAD"]];
	PBGitRevSpecifier *copy = [spec copy];

	// The original copies the description *getter*, so the joined fallback
	// becomes the copy's stored description.
	XCTAssertEqualObjects(copy.description, @"--branches HEAD");
}

@end