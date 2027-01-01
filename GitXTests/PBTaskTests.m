//
//  PBTaskTests.m
//  GitXTests
//

#import <XCTest/XCTest.h>
#import "PBTask.h"
#import "PBGitRepository_PBGitBinarySupport.h"

@interface PBGitRepository (BinarySupportTesting)
- (NSString *)outputForCommand:(NSString *)command retValue:(int *)result;
- (NSString *)outputForArguments:(NSArray *)arguments inputString:(NSString *)input byExtendingEnvironment:(NSDictionary *)environment retValue:(int *)result;
@end

@interface PBBinarySupportPathRepository : PBGitRepository
@end

@interface PBBinarySupportDispatchRepository : PBGitRepository
@property (nonatomic, copy) NSArray *lastArguments;
@end

@implementation PBBinarySupportDispatchRepository
- (NSString *)outputForArguments:(NSArray *)arguments inputString:(NSString *)input byExtendingEnvironment:(NSDictionary *)environment retValue:(int *)result
{
	self.lastArguments = arguments;
	if (result) *result = 27;
	return @"overridden";
}
@end

@implementation PBBinarySupportPathRepository
- (NSURL *)gitURL
{
	return [NSURL fileURLWithPath:@"/tmp/gitx test/.git"];
}
- (NSString *)workingDirectory
{
	return @"/tmp/gitx test";
}
@end

@interface PBBinarySupportTestTask : PBTask
@property BOOL succeeds;
@property (nonatomic, strong) NSError *taskError;
@property (nonatomic, copy) NSString *output;
@end

@implementation PBBinarySupportTestTask
- (BOOL)launchTask:(NSError **)error
{
	if (error) *error = self.taskError;
	return self.succeeds;
}
- (NSString *)standardOutputString
{
	return self.output;
}
@end

@interface PBBinarySupportTestRepository : PBGitRepository
@property (nonatomic, strong) PBBinarySupportTestTask *stubTask;
@property (nonatomic, copy) NSArray *lastArguments;
@end

@implementation PBBinarySupportTestRepository
- (PBTask *)taskWithArguments:(NSArray *)arguments
{
	self.lastArguments = arguments;
	return self.stubTask;
}
@end

@interface PBTaskTests : XCTestCase
@end

@implementation PBTaskTests

- (void)testShortTasksRunningConcurrentlyKeepAllTheirOutput
{
	const NSUInteger taskCount = 400;
	NSString *expected = @"git version 2.0.0\n";
	NSLock *lock = [[NSLock alloc] init];
	NSMutableArray<NSString *> *wrong = [NSMutableArray array];

	dispatch_apply(taskCount, dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^(size_t index) {
		NSError *error = nil;
		NSString *output = [PBTask outputForCommand:@"/bin/echo" arguments:@[ @"git version 2.0.0" ] error:&error];
		if (![output isEqualToString:expected]) {
			[lock lock];
			[wrong addObject:[NSString stringWithFormat:@"#%zu: %@ (%@)", index, output ? [NSString stringWithFormat:@"'%@'", output] : @"nil", error]];
			[lock unlock];
		}
	});

	XCTAssertEqual(wrong.count, 0u, @"tasks that lost their output: %@", wrong);
}

- (void)testRepositoryOutputRemovesOnlyOneTrailingNewlineWhenLongerThanOneCharacter
{
	PBBinarySupportTestRepository *repository = [PBBinarySupportTestRepository new];
	repository.stubTask = [PBBinarySupportTestTask new];
	repository.stubTask.succeeds = YES;
	for (NSArray *test in @[
		@[ @"", @"" ],
		@[ @"\n", @"\n" ],
		@[ @"a\n\n", @"a\n" ],
		@[ @"a\r\n", @"a\r" ],
		@[ @"hello", @"hello" ],
	]) {
		repository.stubTask.output = test[0];
		XCTAssertEqualObjects([repository outputOfTaskWithArguments:@[ @"status" ] error:NULL], test[1]);
		XCTAssertEqualObjects(repository.lastArguments, (@[ @"status" ]));
	}
	unichar characters[] = { 'x', 0xD800, '\n' };
	NSString *unpaired = [NSString stringWithCharacters:characters length:3];
	repository.stubTask.output = unpaired;
	NSString *result = [repository outputOfTaskWithArguments:@[] error:NULL];
	XCTAssertEqual(result.length, 2u);
	XCTAssertEqual([result characterAtIndex:1], 0xD800);
}

- (void)testRepositoryTaskPrependsGitDirectoryIncludingForNilArguments
{
	PBBinarySupportPathRepository *repository = [PBBinarySupportPathRepository new];
	PBTask *task = [repository taskWithArguments:@[ @"status" ]];
	NSTask *process = [task valueForKey:@"task"];
	XCTAssertEqualObjects(process.arguments, (@[ @"--git-dir=/tmp/gitx test/.git", @"status" ]));
	XCTAssertEqualObjects(process.currentDirectoryPath, @"/tmp/gitx test");
	PBTask *withoutArguments = [repository taskWithArguments:nil];
	NSTask *processWithoutArguments = [withoutArguments valueForKey:@"task"];
	XCTAssertEqualObjects(processWithoutArguments.arguments, (@[ @"--git-dir=/tmp/gitx test/.git" ]));
}

- (void)testRepositoryTaskInputErrorsAndLegacyReturnCode
{
	PBBinarySupportTestRepository *repository = [PBBinarySupportTestRepository new];
	repository.stubTask = [PBBinarySupportTestTask new];
	repository.stubTask.succeeds = YES;
	repository.stubTask.output = @"result\n";
	NSDictionary *environment = @{ @"GIT_TEST_VALUE": @"value" };
	int status = -1;
	XCTAssertEqualObjects([repository outputForArguments:@[ @"status" ] inputString:@"input" byExtendingEnvironment:environment retValue:&status], @"result\n");
	XCTAssertEqual(status, 0);
	XCTAssertEqualObjects(repository.stubTask.standardInputData, [@"input" dataUsingEncoding:NSUTF8StringEncoding]);
	XCTAssertEqualObjects(repository.stubTask.additionalEnvironment, environment);

	NSError *failure = [NSError errorWithDomain:PBTaskErrorDomain code:PBTaskNonZeroExitCodeError userInfo:@{ PBTaskTerminationStatusKey: @128 }];
	repository.stubTask.succeeds = NO;
	repository.stubTask.taskError = failure;
	NSError *actualError = nil;
	XCTAssertNil([repository outputOfTaskWithArguments:@[] input:nil error:&actualError]);
	XCTAssertEqual(actualError, failure);
	XCTAssertNil([repository outputForArguments:@[] inputString:nil byExtendingEnvironment:nil retValue:&status]);
	XCTAssertEqual(status, 128);

	repository.stubTask.taskError = [NSError errorWithDomain:PBTaskErrorDomain code:PBTaskLaunchError userInfo:nil];
	XCTAssertNil([repository outputForArguments:@[] inputString:nil byExtendingEnvironment:nil retValue:&status]);
	XCTAssertEqual(status, 1);
	repository.stubTask.taskError = nil;
	actualError = nil;
	XCTAssertNil([repository outputOfTaskWithArguments:@[] input:nil error:&actualError]);
	XCTAssertNil(actualError);
	XCTAssertNil([repository outputForArguments:@[] inputString:nil byExtendingEnvironment:nil retValue:&status]);
	XCTAssertEqual(status, 1);
}

- (void)testRepositoryTaskInputIsClearedOnlyForModernMethods
{
	PBBinarySupportTestRepository *repository = [PBBinarySupportTestRepository new];
	repository.stubTask = [PBBinarySupportTestTask new];
	repository.stubTask.succeeds = YES;
	NSData *input = [@"previous" dataUsingEncoding:NSUTF8StringEncoding];
	repository.stubTask.standardInputData = input;
	[repository outputOfTaskWithArguments:@[] input:nil error:NULL];
	XCTAssertNil(repository.stubTask.standardInputData);
	repository.stubTask.standardInputData = input;
	[repository outputForArguments:@[] inputString:nil byExtendingEnvironment:nil retValue:NULL];
	XCTAssertEqual(repository.stubTask.standardInputData, input);
}

- (void)testLegacyCommandForwardingDispatchesToSubclass
{
	PBBinarySupportDispatchRepository *repository = [PBBinarySupportDispatchRepository new];
	int status = -1;
	XCTAssertEqualObjects([repository outputForCommand:@"a  b" retValue:&status], @"overridden");
	XCTAssertEqualObjects(repository.lastArguments, (@[ @"a", @"", @"b" ]));
	XCTAssertEqual(status, 27);
}

@end
