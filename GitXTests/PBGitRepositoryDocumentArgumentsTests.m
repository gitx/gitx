//
//  PBGitRepositoryDocumentArgumentsTests.m
//  GitXTests
//

#import <XCTest/XCTest.h>
#import "PBGitRepositoryDocument.h"
#import "PBGitRepository.h"
#import "PBGitHistoryList.h"
#import "PBGitRevSpecifier.h"
#import "GitXScriptingConstants.h"

@interface PBDocumentWindowProbe : NSObject
@property (nonatomic, strong) id commitSender;
@property (nonatomic, strong) id historySender;
@end

@implementation PBDocumentWindowProbe
- (void)showCommitView:(id)sender { self.commitSender = sender; }
- (void)showHistoryView:(id)sender { self.historySender = sender; }
@end

@interface PBDocumentActionProbe : PBGitRepositoryDocument
@property (nonatomic, strong) PBDocumentWindowProbe *windowProbe;
@end

@implementation PBDocumentActionProbe
- (PBGitWindowController *)windowController { return (id)self.windowProbe; }
@end

@interface PBGitRepositoryDocumentArgumentsTests : XCTestCase
@property (nonatomic, strong) PBGitRepositoryDocument *document;
@property (nonatomic, strong) NSURL *repositoryURL;
@property (nonatomic, strong) id settingToPutBack;
@end

@implementation PBGitRepositoryDocumentArgumentsTests

- (void)runGit:(NSArray<NSString *> *)arguments
{
	NSTask *task = [[NSTask alloc] init];
	task.executableURL = [NSURL fileURLWithPath:@"/usr/bin/git"];
	task.currentDirectoryURL = self.repositoryURL;
	task.arguments = arguments;
	task.environment = @{@"GIT_AUTHOR_NAME" : @"t",
						 @"GIT_AUTHOR_EMAIL" : @"t@t",
						 @"GIT_COMMITTER_NAME" : @"t",
						 @"GIT_COMMITTER_EMAIL" : @"t@t",
						 @"PATH" : @"/usr/bin:/bin",
						 @"GIT_CONFIG_GLOBAL" : @"/dev/null",
						 @"GIT_CONFIG_SYSTEM" : @"/dev/null"};

	NSError *error = nil;
	XCTAssertTrue([task launchAndReturnError:&error], @"%@", error);
	[task waitUntilExit];
	XCTAssertEqual(task.terminationStatus, 0, @"git %@ failed", arguments.firstObject);
}

- (void)setUp
{
	[super setUp];
	self.continueAfterFailure = NO;

	// Handling the arguments leaves the stage view, which is a preference of
	// whoever runs the tests.
	self.settingToPutBack = [[NSUserDefaults standardUserDefaults] objectForKey:@"PBShowStageView"];

	self.repositoryURL = [[NSURL fileURLWithPath:NSTemporaryDirectory()] URLByAppendingPathComponent:[NSUUID UUID].UUIDString];
	[[NSFileManager defaultManager] createDirectoryAtURL:self.repositoryURL withIntermediateDirectories:YES attributes:nil error:NULL];

	[self runGit:@[ @"init", @"-q" ]];
	[self runGit:@[ @"symbolic-ref", @"HEAD", @"refs/heads/branch_one" ]];
	[self runGit:@[ @"commit", @"-q", @"--allow-empty", @"-m", @"root" ]];
	[self runGit:@[ @"branch", @"branch_two" ]];
	// git lists this one first when asked for branch_two
	[self runGit:@[ @"branch", @"another/branch_two" ]];
	[self runGit:@[ @"tag", @"tag_one" ]];

	NSError *error = nil;
	self.document = [[PBGitRepositoryDocument alloc] initWithContentsOfURL:self.repositoryURL ofType:PBGitRepositoryDocumentType error:&error];
	XCTAssertNotNil(self.document, @"%@", error);
}

// Deleting the repository under a walk that is still running makes it fail.
- (void)waitForTheRevisionListToSettle
{
	PBGitHistoryList *revisionList = self.document.repository.revisionList;
	NSDate *limit = [NSDate dateWithTimeIntervalSinceNow:30];

	while (revisionList.isUpdating && [limit timeIntervalSinceNow] > 0)
		[[NSRunLoop currentRunLoop] runMode:NSDefaultRunLoopMode beforeDate:[NSDate dateWithTimeIntervalSinceNow:0.01]];

	XCTAssertFalse(revisionList.isUpdating, @"the revision list is still walking the repository");
}

- (void)tearDown
{
	[self.document.repository.revisionList cleanup];
	[self waitForTheRevisionListToSettle];
	[self.document close];
	self.document = nil;
	[[NSFileManager defaultManager] removeItemAtURL:self.repositoryURL error:NULL];

	if (self.settingToPutBack)
		[[NSUserDefaults standardUserDefaults] setObject:self.settingToPutBack forKey:@"PBShowStageView"];
	else
		[[NSUserDefaults standardUserDefaults] removeObjectForKey:@"PBShowStageView"];

	[super tearDown];
}

- (void)assertOption:(NSString *)option selectsBranchWithFilter:(PBGitXBranchFilterType)filter
{
	XCTAssertNotEqualObjects(self.document.repository.currentBranch.description, @"branch_two");

	XCTAssertNoThrow([self.document handleGitXScriptingArguments:(@[ option, @"branch_two" ])]);

	XCTAssertEqual(self.document.repository.currentBranchFilter, filter);
	XCTAssertEqualObjects(self.document.repository.currentBranch.simpleRef, @"refs/heads/branch_two");
}

- (void)testAllSelectsTheNamedBranch
{
	[self assertOption:@"--all" selectsBranchWithFilter:kGitXAllBranchesFilter];
}

- (void)testLocalSelectsTheNamedBranch
{
	[self assertOption:@"--local" selectsBranchWithFilter:kGitXLocalRemoteBranchesFilter];
}

- (void)testBranchSelectsTheNamedBranch
{
	[self assertOption:@"--branch" selectsBranchWithFilter:kGitXSelectedBranchFilter];
}

- (void)testABranchWithoutAFilterIsSelected
{
	[self.document handleGitXScriptingArguments:@[ @"branch_two" ]];

	XCTAssertEqualObjects(self.document.repository.currentBranch.simpleRef, @"refs/heads/branch_two");
}

- (void)testATagIsSelected
{
	XCTAssertNoThrow([self.document handleGitXScriptingArguments:(@[ @"--branch", @"tag_one" ])]);

	XCTAssertEqualObjects(self.document.repository.currentBranch.simpleRef, @"refs/tags/tag_one");
}

- (void)testANameNoRefHasIsNotResolved
{
	XCTAssertNil([self.document.repository refForName:@"no_such_branch"]);
}

- (void)testARevListOptionIsNotTakenForARef
{
	for (NSString *option in @[ @"--branches", @"--tags" ]) {
		[self.document handleGitXScriptingArguments:@[ option ]];

		XCTAssertEqualObjects(self.document.repository.currentBranch.parameters, @[ option ]);
	}
}

- (void)testSeveralArgumentsAfterTheFilterAreAllKept
{
	XCTAssertNoThrow([self.document handleGitXScriptingArguments:(@[ @"--all", @"branch_one", @"branch_two" ])]);

	XCTAssertEqualObjects(self.document.repository.currentBranch.parameters, (@[ @"branch_one", @"branch_two" ]));
}

- (void)testAFilterAloneKeepsTheCurrentBranch
{
	PBGitRevSpecifier *before = self.document.repository.currentBranch;

	XCTAssertNoThrow([self.document handleGitXScriptingArguments:@[ @"--local" ]]);

	XCTAssertEqual(self.document.repository.currentBranchFilter, kGitXLocalRemoteBranchesFilter);
	XCTAssertEqualObjects(self.document.repository.currentBranch, before);
}

- (NSAppleEventDescriptor *)openEventWithOptions:(NSAppleEventDescriptor *)options
{
	NSAppleEventDescriptor *event = [NSAppleEventDescriptor appleEventWithEventClass:kCoreEventClass
																			 eventID:kAEOpenDocuments
																	targetDescriptor:nil
																			returnID:kAutoGenerateReturnID
																	   transactionID:kAnyTransactionID];
	if (options)
		[event setParamDescriptor:options forKeyword:kGitXAEKeyOpenOptions];
	return event;
}

// The first open event after a launch never becomes a script command, so the
// options are read from the event itself.
- (void)testTheOptionsAreReadFromTheOpenEvent
{
	NSAppleEventDescriptor *options = [NSAppleEventDescriptor listDescriptor];
	[options insertDescriptor:[NSAppleEventDescriptor descriptorWithString:@"--all"] atIndex:1];
	[options insertDescriptor:[NSAppleEventDescriptor descriptorWithString:@"branch_two"] atIndex:2];

	XCTAssertEqualObjects([PBGitRepositoryDocument openOptionsFromAppleEvent:[self openEventWithOptions:options]], (@[ @"--all", @"branch_two" ]));
}

- (void)testASingleOptionNeedsNoList
{
	NSAppleEventDescriptor *option = [NSAppleEventDescriptor descriptorWithString:@"--commit"];

	XCTAssertEqualObjects([PBGitRepositoryDocument openOptionsFromAppleEvent:[self openEventWithOptions:option]], @[ @"--commit" ]);
}

- (void)testAnOpenEventWithoutOptionsHasNone
{
	XCTAssertEqual([PBGitRepositoryDocument openOptionsFromAppleEvent:[self openEventWithOptions:nil]].count, 0);
	XCTAssertEqual([PBGitRepositoryDocument openOptionsFromAppleEvent:nil].count, 0);
}

- (void)testDocumentNeverReportsUnsavedChanges
{
	[self.document updateChangeCount:NSChangeDone];
	XCTAssertFalse(self.document.isDocumentEdited);
}

- (void)testViewActionsForwardTheOriginalSenderToTheWindowController
{
	PBDocumentActionProbe *document = [PBDocumentActionProbe new];
	document.windowProbe = [PBDocumentWindowProbe new];
	id sender = [NSObject new];
	[document showCommitView:sender];
	[document showHistoryView:sender];
	XCTAssertEqual(document.windowProbe.commitSender, sender);
	XCTAssertEqual(document.windowProbe.historySender, sender);
	[document close];
}

- (void)testViewActionsAllowAnAbsentWindowController
{
	PBGitRepositoryDocument *document = [PBGitRepositoryDocument new];
	XCTAssertNoThrow([document showCommitView:nil]);
	XCTAssertNoThrow([document showHistoryView:nil]);
	[document close];
}

@end
