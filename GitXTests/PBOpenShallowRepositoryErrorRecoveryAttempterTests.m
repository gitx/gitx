//
//  PBOpenShallowRepositoryErrorRecoveryAttempterTests.m
//  GitXTests
//
//  Characterization tests for PBOpenShallowRepositoryErrorRecoveryAttempter,
//  written before its Objective-C-to-Swift migration.  The recovery option
//  that runs the unshallow command (index 1) launches a terminal application,
//  so no test exercises that branch; only the safe options, the dialog
//  contract, and the runtime surface AppKit drives are covered.
//

#import <XCTest/XCTest.h>

#import "PBOpenShallowRepositoryErrorRecoveryAttempter.h"

// The recovery method is not declared in the header; AppKit drives the
// attempter through it via the informal NSErrorRecoveryAttempting contract.
// Declaring it here lets the tests call it directly.
@interface PBOpenShallowRepositoryErrorRecoveryAttempter (RecoveryContract)
- (BOOL)attemptRecoveryFromError:(NSError *)error optionIndex:(NSUInteger)recoveryOptionIndex;
@end

@interface PBOpenShallowRepositoryErrorRecoveryAttempterTests : XCTestCase
@end

@implementation PBOpenShallowRepositoryErrorRecoveryAttempterTests

- (NSError *)testError
{
	return [NSError errorWithDomain:@"GitXTests" code:1 userInfo:nil];
}

- (void)testInitReturnsAnAttempterThatAnswersTheRecoverySelector
{
	PBOpenShallowRepositoryErrorRecoveryAttempter *attempter =
		[[PBOpenShallowRepositoryErrorRecoveryAttempter alloc] initWithURL:[NSURL fileURLWithPath:@"/tmp"]];

	XCTAssertNotNil(attempter);
	XCTAssertTrue([attempter respondsToSelector:@selector(attemptRecoveryFromError:optionIndex:)],
				  @"AppKit drives the attempter through attemptRecoveryFromError:optionIndex:");
}

- (void)testErrorDialogButtonNames
{
	NSArray<NSString *> *names = [PBOpenShallowRepositoryErrorRecoveryAttempter errorDialogButtonNames];

	// Neither key is translated in any bundled strings file, so the keys
	// themselves come back in every locale.
	XCTAssertEqualObjects(names, (@[@"OK", @"Run command in Terminal"]));
}

- (void)testNonUnshallowOptionIndexDoesNotRecover
{
	PBOpenShallowRepositoryErrorRecoveryAttempter *attempter =
		[[PBOpenShallowRepositoryErrorRecoveryAttempter alloc] initWithURL:[NSURL fileURLWithPath:@"/tmp"]];

	NSError *error = [self testError];
	XCTAssertFalse([attempter attemptRecoveryFromError:error optionIndex:0]);
	XCTAssertFalse([attempter attemptRecoveryFromError:error optionIndex:2]);
	XCTAssertFalse([attempter attemptRecoveryFromError:error optionIndex:NSUIntegerMax]);
}

@end