#import <XCTest/XCTest.h>

#import "PBCreateTagSheet.h"
#import "PBGitRef.h"
#import "PBGitRepository.h"
#import "PBGitRevSpecifier.h"
#import "PBGitWindowController.h"

@interface PBCreateTagSheet (Testing)
- (void)beginCreateTagSheetAtRefish:(id<PBGitRefish>)refish completionHandler:(RJSheetCompletionHandler)handler;
@end

@interface PBTagSheetRepository : PBGitRepository
@property BOOL validName;
@property (nonatomic, copy) NSString *checkedName;
@property (nonatomic, copy) NSArray<PBGitRevSpecifier *> *testBranches;
@end

@implementation PBTagSheetRepository
- (BOOL)checkRefFormat:(NSString *)name
{
	self.checkedName = name;
	return self.validName;
}
- (NSArray<PBGitRevSpecifier *> *)branches
{
	return self.testBranches;
}
@end

static id PBPresentedTagSheet;
static RJSheetCompletionHandler PBTagCompletion;

@interface PBTagSheetProbe : PBCreateTagSheet
@property (nonatomic, strong) PBTagSheetRepository *testRepository;
@property (nonatomic, strong) id acceptedSender;
@property (nonatomic, strong) id cancelledSender;
@end

@implementation PBTagSheetProbe
- (PBGitRepository *)repository
{
	return self.testRepository;
}
- (void)acceptSheet:(id)sender
{
	self.acceptedSender = sender;
}
- (void)cancelSheet:(id)sender
{
	self.cancelledSender = sender;
}
- (void)beginSheetWithCompletionHandler:(RJSheetCompletionHandler)handler
{
	PBPresentedTagSheet = self;
	PBTagCompletion = handler;
}
@end

@interface PBCreateTagSheetTests : XCTestCase
@end

@implementation PBCreateTagSheetTests

- (void)tearDown
{
	PBPresentedTagSheet = nil;
	PBTagCompletion = nil;
	[super tearDown];
}

- (PBTagSheetProbe *)sheetWithRepository:(PBTagSheetRepository *)repository
{
	PBTagSheetProbe *sheet = [[PBTagSheetProbe alloc] initWithWindowNibName:@"PBCreateTagSheet"];
	sheet.testRepository = repository;
	XCTAssertNotNil(sheet.window);
	return sheet;
}

- (void)testFactoryPreservesSubclassAndPreparesNibAndTarget
{
	PBGitWindowController *controller = [PBGitWindowController new];
	PBGitRef *ref = [PBGitRef refFromString:@"refs/heads/main"];
	__block BOOL called = NO;
	[PBTagSheetProbe beginSheetWithRefish:ref
						 windowController:controller
						completionHandler:^(id sheet, NSModalResponse result) {
							called = YES;
						}];

	XCTAssertTrue([PBPresentedTagSheet isMemberOfClass:PBTagSheetProbe.class]);
	PBTagSheetProbe *sheet = PBPresentedTagSheet;
	XCTAssertEqual(sheet.targetRefish, ref);
	XCTAssertEqual(sheet.windowController, controller);
	XCTAssertNotNil(sheet.tagNameField);
	XCTAssertNotNil(sheet.tagMessageText);
	XCTAssertNotNil(sheet.errorMessageField);
	XCTAssertEqualObjects(sheet.errorMessageField.stringValue, @"");
	XCTAssertNotNil(PBTagCompletion);
	PBTagCompletion(sheet, NSModalResponseOK);
	XCTAssertTrue(called);
}

- (void)testInvalidNameIsReportedWithoutAccepting
{
	PBTagSheetRepository *repository = [PBTagSheetRepository new];
	PBTagSheetProbe *sheet = [self sheetWithRepository:repository];
	sheet.tagNameField.stringValue = @"bad name";
	sheet.errorMessageField.hidden = NO;

	[sheet createTag:self];

	XCTAssertEqualObjects(repository.checkedName, @"refs/tags/bad name");
	XCTAssertEqualObjects(sheet.errorMessageField.stringValue, @"Invalid name");
	XCTAssertFalse(sheet.errorMessageField.hidden);
	XCTAssertNil(sheet.acceptedSender);
}

- (void)testExistingTagIsRejectedButSameNamedBranchIsNot
{
	PBTagSheetRepository *repository = [PBTagSheetRepository new];
	repository.validName = YES;
	PBGitRef *tag = [PBGitRef refFromString:@"refs/tags/v1"];
	repository.testBranches = @[ [[PBGitRevSpecifier alloc] initWithRef:tag] ];
	PBTagSheetProbe *sheet = [self sheetWithRepository:repository];
	sheet.tagNameField.stringValue = @"v1";
	[sheet createTag:self];
	XCTAssertEqualObjects(sheet.errorMessageField.stringValue, @"Tag already exists");
	XCTAssertFalse(sheet.errorMessageField.hidden);
	XCTAssertNil(sheet.acceptedSender);

	PBGitRef *branch = [PBGitRef refFromString:@"refs/heads/v1"];
	repository.testBranches = @[ [[PBGitRevSpecifier alloc] initWithRef:branch] ];
	[sheet createTag:self];
	XCTAssertTrue(sheet.errorMessageField.hidden);
	XCTAssertEqual(sheet.acceptedSender, self);
}

- (void)testCloseCancelsWithOriginalSender
{
	PBTagSheetProbe *sheet = [self sheetWithRepository:[PBTagSheetRepository new]];
	[sheet closeCreateTagSheet:self];
	XCTAssertEqual(sheet.cancelledSender, self);
}

- (void)testValidNameIsAcceptedWhenBranchesAreUnavailable
{
	PBTagSheetRepository *repository = [PBTagSheetRepository new];
	repository.validName = YES;
	PBTagSheetProbe *sheet = [self sheetWithRepository:repository];
	sheet.tagNameField.stringValue = @"new-tag";
	[sheet createTag:self];
	XCTAssertEqual(sheet.acceptedSender, self);
}

@end
