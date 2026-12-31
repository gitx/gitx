//
//  PBGitSidebarRefFocusTests.m
//  GitXTests
//

#import <XCTest/XCTest.h>
#import "PBGitRepository.h"
#import "PBGitRef.h"
#import "PBGitWindowController.h"
#import "PBGitSidebarController.h"
#import "PBSourceViewItem.h"
#import "PBGitHistoryController.h"
#import "PBGitRevSpecifier.h"

@interface PBGitHistoryController (RefFocusTesting)
- (PBGitRef *)clickedRefInCommitList;
- (void)didClickCommitList:(id)sender;
@end

@interface PBGitSidebarController (RefFocusTesting)
- (void)clicked:(id)sender;
- (void)reloadPreservingSelection;
- (id)outlineView:(NSOutlineView *)view child:(NSInteger)index ofItem:(id)item;
- (NSInteger)outlineView:(NSOutlineView *)view numberOfChildrenOfItem:(id)item;
- (BOOL)outlineView:(NSOutlineView *)view isItemExpandable:(id)item;
- (BOOL)outlineView:(NSOutlineView *)view isGroupItem:(id)item;
- (BOOL)outlineView:(NSOutlineView *)view shouldSelectItem:(id)item;
- (BOOL)outlineView:(NSOutlineView *)view shouldShowOutlineCellForItem:(id)item;
- (id)outlineView:(NSOutlineView *)view objectValueForTableColumn:(NSTableColumn *)column byItem:(id)item;
@end

@interface PBRefFocusStubClick : NSObject
@property (nonatomic) NSInteger clickedRow;
@end

@implementation PBRefFocusStubClick
@end

@interface PBRefFocusStubHistoryController : PBGitHistoryController
@property (nonatomic, strong) PBGitRef *stubClickedRef;
@end

@implementation PBRefFocusStubHistoryController

- (PBGitRef *)clickedRefInCommitList
{
	return self.stubClickedRef;
}

@end

@interface PBRefFocusStubWindowController : PBGitWindowController
@property (nonatomic, strong) PBGitRepository *stubRepository;
@end

@implementation PBRefFocusStubWindowController

- (PBGitRepository *)repository
{
	return self.stubRepository;
}

@end

@interface PBGitSidebarRefFocusTests : XCTestCase
@property (nonatomic, strong) NSURL *repositoryURL;
@property (nonatomic, strong) PBGitRepository *repository;
@property (nonatomic, strong) PBRefFocusStubWindowController *windowController;
@property (nonatomic, strong) id settingToPutBack;
@property (nonatomic, strong) id filterToPutBack;
@end

@implementation PBGitSidebarRefFocusTests

- (void)runGit:(NSArray<NSString *> *)arguments
{
	[self runGit:arguments input:nil];
}

- (void)runGit:(NSArray<NSString *> *)arguments input:(NSString *)input
{
	NSTask *task = [[NSTask alloc] init];
	task.executableURL = [NSURL fileURLWithPath:@"/usr/bin/git"];
	task.currentDirectoryURL = self.repositoryURL;
	task.arguments = arguments;
	task.environment = @{@"GIT_AUTHOR_NAME" : @"t", @"GIT_AUTHOR_EMAIL" : @"t@t", @"GIT_COMMITTER_NAME" : @"t", @"GIT_COMMITTER_EMAIL" : @"t@t", @"PATH" : @"/usr/bin:/bin", @"GIT_CONFIG_GLOBAL" : @"/dev/null", @"GIT_CONFIG_SYSTEM" : @"/dev/null"};

	NSPipe *inputPipe = [NSPipe pipe];
	task.standardInput = inputPipe;

	NSError *error = nil;
	if (![task launchAndReturnError:&error]) {
		XCTFail(@"git %@ did not start: %@", arguments.firstObject, error);
		return;
	}

	[inputPipe.fileHandleForWriting writeData:[input ?: @"" dataUsingEncoding:NSUTF8StringEncoding]];
	[inputPipe.fileHandleForWriting closeFile];
	[task waitUntilExit];
	XCTAssertEqual(task.terminationStatus, 0, @"git %@ failed", arguments);
}

- (void)setUp
{
	[super setUp];

	self.settingToPutBack = [[NSUserDefaults standardUserDefaults] objectForKey:@"PBShowStageView"];
	[[NSUserDefaults standardUserDefaults] setBool:NO forKey:@"PBShowStageView"];
	self.filterToPutBack = [[NSUserDefaults standardUserDefaults] objectForKey:@"PBBranchFilter"];
	[[NSUserDefaults standardUserDefaults] setInteger:kGitXAllBranchesFilter forKey:@"PBBranchFilter"];

	self.repositoryURL = [[NSURL fileURLWithPath:NSTemporaryDirectory()] URLByAppendingPathComponent:[NSUUID UUID].UUIDString];
	[[NSFileManager defaultManager] createDirectoryAtURL:self.repositoryURL withIntermediateDirectories:YES attributes:nil error:NULL];

	[self runGit:@[ @"init", @"-q" ]];
	[self runGit:@[ @"symbolic-ref", @"HEAD", @"refs/heads/branch_000" ]];
	[self runGit:@[ @"commit", @"-q", @"--allow-empty", @"-m", @"root" ]];
	[self runGit:@[ @"tag", @"lightweight" ]];
	[self runGit:@[ @"tag", @"-a", @"-m", @"a message", @"annotated" ]];

	NSMutableString *branches = [NSMutableString string];
	for (int i = 1; i < 100; i++)
		[branches appendFormat:@"create refs/heads/branch_%03d HEAD\n", i];
	[self runGit:@[ @"update-ref", @"--stdin" ] input:branches];

	[self openWindow];
}

- (void)openWindow
{
	NSError *error = nil;
	self.repository = [[PBGitRepository alloc] initWithURL:self.repositoryURL error:&error];
	XCTAssertNotNil(self.repository, @"%@", error);

	self.windowController = [[PBRefFocusStubWindowController alloc] init];
	self.windowController.stubRepository = self.repository;
	XCTAssertNotNil(self.windowController.window, @"asking for the window is what loads the sidebar");
}

- (void)tearDown
{
	[self.windowController close];

	if (self.settingToPutBack)
		[[NSUserDefaults standardUserDefaults] setObject:self.settingToPutBack forKey:@"PBShowStageView"];
	else
		[[NSUserDefaults standardUserDefaults] removeObjectForKey:@"PBShowStageView"];

	if (self.filterToPutBack)
		[[NSUserDefaults standardUserDefaults] setObject:self.filterToPutBack forKey:@"PBBranchFilter"];
	else
		[[NSUserDefaults standardUserDefaults] removeObjectForKey:@"PBBranchFilter"];

	[[NSFileManager defaultManager] removeItemAtURL:self.repositoryURL error:NULL];

	[super tearDown];
}

- (BOOL)selectedRowIsOnScreen
{
	NSOutlineView *sourceView = self.windowController.sidebarViewController.sourceView;

	return NSLocationInRange(sourceView.selectedRow, [sourceView rowsInRect:sourceView.visibleRect]);
}

- (NSString *)selectedRefName
{
	NSOutlineView *sourceView = self.windowController.sidebarViewController.sourceView;

	PBSourceViewItem *item = [sourceView itemAtRow:sourceView.selectedRow];

	return item.ref.ref;
}

- (void)testReturningToTheCheckedOutBranchScrollsTheSidebarToIt
{
	[self.windowController.sidebarViewController selectAndRevealRef:[PBGitRef refFromString:@"refs/heads/branch_099"]];

	[self.repository readCurrentBranch];

	XCTAssertEqualObjects([self selectedRefName], @"refs/heads/branch_000");
	XCTAssertTrue([self selectedRowIsOnScreen], @"the selected row is scrolled out of view");
}

- (void)testRereadingTheCurrentBranchLeavesTheSidebarWhereItIs
{
	NSOutlineView *sourceView = self.windowController.sidebarViewController.sourceView;
	[sourceView scrollRowToVisible:sourceView.numberOfRows - 1];
	NSRect before = sourceView.visibleRect;

	[self.repository readCurrentBranch];

	XCTAssertFalse([self selectedRowIsOnScreen], @"the test needs the selection out of view");
	XCTAssertTrue(NSEqualRects(sourceView.visibleRect, before), @"the sidebar scrolled although the selection did not move");
}

- (void)testOpeningTheWindowScrollsTheSidebarToTheCheckedOutBranch
{
	[self.windowController close];
	[self runGit:@[ @"symbolic-ref", @"HEAD", @"refs/heads/branch_099" ]];
	[self openWindow];

	XCTAssertEqualObjects([self selectedRefName], @"refs/heads/branch_099");
	XCTAssertTrue([self selectedRowIsOnScreen], @"the selected row is scrolled out of view");
}

- (void)testSelectingARefScrollsTheSidebarToIt
{
	[self.windowController.sidebarViewController selectAndRevealRef:[PBGitRef refFromString:@"refs/heads/branch_099"]];

	XCTAssertEqualObjects([self selectedRefName], @"refs/heads/branch_099");
	XCTAssertTrue([self selectedRowIsOnScreen], @"the selected row is scrolled out of view");
}

- (void)testSelectingAMissingRefDoesNotChangeTheSelection
{
	PBGitSidebarController *sidebar = self.windowController.sidebarViewController;
	NSInteger selectedRow = sidebar.sourceView.selectedRow;
	PBGitRevSpecifier *branch = self.repository.currentBranch;
	[sidebar selectAndRevealRef:[PBGitRef refFromString:@"refs/heads/not-present"]];
	XCTAssertEqual(sidebar.sourceView.selectedRow, selectedRow);
	XCTAssertEqual(self.repository.currentBranch, branch);
}

- (void)testReloadPreservesTheSelectedItem
{
	PBGitSidebarController *sidebar = self.windowController.sidebarViewController;
	[sidebar selectAndRevealRef:[PBGitRef refFromString:@"refs/heads/branch_050"]];
	id selected = [sidebar.sourceView itemAtRow:sidebar.sourceView.selectedRow];
	PBGitRevSpecifier *branch = self.repository.currentBranch;
	[sidebar reloadPreservingSelection];
	XCTAssertEqual([sidebar.sourceView itemAtRow:sidebar.sourceView.selectedRow], selected);
	XCTAssertEqual(self.repository.currentBranch, branch);
}

- (void)testSidebarOutlineDataSourceHandlesRootsAndMissingItems
{
	PBGitSidebarController *sidebar = self.windowController.sidebarViewController;
	PBSourceViewItem *group = sidebar.items.firstObject;
	XCTAssertEqual([sidebar outlineView:nil numberOfChildrenOfItem:nil], sidebar.items.count);
	XCTAssertEqual([sidebar outlineView:nil child:0 ofItem:nil], group);
	XCTAssertEqual([sidebar outlineView:nil numberOfChildrenOfItem:group], group.sortedChildren.count);
	XCTAssertEqual([sidebar outlineView:nil isItemExpandable:group], group.sortedChildren.count > 0);
	XCTAssertTrue([sidebar outlineView:nil isGroupItem:group]);
	XCTAssertFalse([sidebar outlineView:nil isGroupItem:nil]);
	XCTAssertTrue([sidebar outlineView:nil shouldSelectItem:nil]);
	XCTAssertTrue([sidebar outlineView:nil shouldShowOutlineCellForItem:nil]);
	XCTAssertNil([sidebar outlineView:nil objectValueForTableColumn:nil byItem:nil]);
	XCTAssertThrows([sidebar outlineView:nil child:-1 ofItem:nil]);
}

- (void)clickLabelInCommitList:(NSString *)refName
{
	PBRefFocusStubHistoryController *history = [[PBRefFocusStubHistoryController alloc] initWithRepository:self.repository
																						   superController:self.windowController];
	history.stubClickedRef = [PBGitRef refFromString:refName];
	[history didClickCommitList:nil];
}

- (void)assertClickingLabelFocuses:(NSString *)refName
{
	[self clickLabelInCommitList:refName];

	XCTAssertEqualObjects([self selectedRefName], refName);
	XCTAssertEqualObjects(self.repository.currentBranch.ref.ref, refName);
	XCTAssertTrue([self selectedRowIsOnScreen], @"the selected row is scrolled out of view");
}

- (void)testClickingALightweightTagLabelFocusesTheTag
{
	[self assertClickingLabelFocuses:@"refs/tags/lightweight"];
}

- (void)testClickingAnAnnotatedTagLabelFocusesTheTag
{
	[self assertClickingLabelFocuses:@"refs/tags/annotated"];
}

- (void)testClickingABranchLabelStillFocusesTheBranch
{
	[self assertClickingLabelFocuses:@"refs/heads/branch_050"];
}

- (void)assertClickingLabelKeepsTheHistory:(NSString *)refName
{
	[self clickLabelInCommitList:refName];

	XCTAssertEqualObjects([self selectedRefName], refName);
	XCTAssertEqualObjects(self.repository.currentBranch.ref.ref, @"refs/heads/branch_000");
	XCTAssertTrue([self selectedRowIsOnScreen], @"the selected row is scrolled out of view");
}

- (void)testClickingATagLabelUnderTheSelectedBranchFilterKeepsTheHistory
{
	self.repository.currentBranchFilter = kGitXSelectedBranchFilter;

	[self assertClickingLabelKeepsTheHistory:@"refs/tags/lightweight"];
}

- (void)testClickingABranchLabelUnderTheSelectedBranchFilterKeepsTheHistory
{
	self.repository.currentBranchFilter = kGitXSelectedBranchFilter;

	[self assertClickingLabelKeepsTheHistory:@"refs/heads/branch_050"];
}

- (void)testClickingARemoteLabelUnderTheLocalFilterKeepsTheHistory
{
	[self.windowController close];
	[self runGit:@[ @"update-ref", @"refs/remotes/origin/main", @"HEAD" ]];
	[self openWindow];
	self.repository.currentBranchFilter = kGitXLocalRemoteBranchesFilter;

	[self assertClickingLabelKeepsTheHistory:@"refs/remotes/origin/main"];
}

- (void)testClickingATagLabelInACustomRevListKeepsTheHistory
{
	PBGitRevSpecifier *revList = [self.repository addBranch:[[PBGitRevSpecifier alloc] initWithParameters:@[ @"branch_000", @"--" ]]];
	self.repository.currentBranch = revList;

	[self clickLabelInCommitList:@"refs/tags/lightweight"];

	XCTAssertEqualObjects([self selectedRefName], @"refs/tags/lightweight");
	XCTAssertEqualObjects(self.repository.currentBranch, revList);
	XCTAssertTrue([self selectedRowIsOnScreen], @"the selected row is scrolled out of view");
}

- (void)testClickingAHighlightedLabelUnderTheAllFilterFocusesIt
{
	self.repository.currentBranchFilter = kGitXSelectedBranchFilter;
	[self clickLabelInCommitList:@"refs/tags/lightweight"];
	self.repository.currentBranchFilter = kGitXAllBranchesFilter;

	[self assertClickingLabelFocuses:@"refs/tags/lightweight"];
}

- (void)testClickingTheFocusedRefInTheSidebarShowsItsHistory
{
	self.repository.currentBranchFilter = kGitXSelectedBranchFilter;
	[self clickLabelInCommitList:@"refs/tags/lightweight"];

	PBGitSidebarController *sidebar = self.windowController.sidebarViewController;
	PBRefFocusStubClick *click = [[PBRefFocusStubClick alloc] init];
	click.clickedRow = sidebar.sourceView.selectedRow;
	[sidebar clicked:click];

	XCTAssertEqualObjects(self.repository.currentBranch.ref.ref, @"refs/tags/lightweight");
}

@end
