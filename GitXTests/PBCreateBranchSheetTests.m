#import <XCTest/XCTest.h>
#import "PBCreateBranchSheet.h"
#import "PBGitDefaults.h"
#import "PBGitRef.h"
#import "PBGitRepository.h"
#import "PBGitRepositoryDocument.h"
#import "PBGitWindowController.h"

@interface PBCreateBranchSheet (Testing)
- (instancetype)initWithWindowController:(PBGitWindowController *)windowController atRefish:(id<PBGitRefish>)ref;
- (void)beginCreateBranchSheetAtRefish:(id<PBGitRefish>)ref completionHandler:(nullable RJSheetCompletionHandler)handler;
@end

@interface PBBranchTestRepository : PBGitRepository
@property BOOL validName;
@property BOOL existingRef;
@property (nonatomic, copy) NSString *checkedName;
@end

@implementation PBBranchTestRepository
- (BOOL)checkRefFormat:(NSString *)name
{
	self.checkedName = name;
	return self.validName;
}
- (BOOL)refExists:(PBGitRef *)ref
{
	return self.existingRef;
}
@end

@interface PBBranchTestDocument : PBGitRepositoryDocument
@property (nonatomic, strong) PBBranchTestRepository *testRepository;
@end

@implementation PBBranchTestDocument
- (PBGitRepository *)repository
{
	return self.testRepository;
}
@end

@interface PBBranchEqualTypeRef : NSObject <PBGitRefish>
@property (nonatomic, copy) NSString *refishType;
@end

@implementation PBBranchEqualTypeRef
- (NSString *)refishName
{
	return @"refs/remotes/origin/feature";
}
- (NSString *)shortName
{
	return @"origin/feature";
}
@end

@interface PBBranchNilShortNameRef : PBBranchEqualTypeRef
@end

@implementation PBBranchNilShortNameRef
- (NSString *)refishType
{
	return kGitXRemoteBranchType;
}
- (NSString *)shortName
{
	return nil;
}
@end

static id PBPresentedBranchSheet;

@interface PBBranchTestSheet : PBCreateBranchSheet
@property (nonatomic, strong) PBBranchTestRepository *testRepository;
@property (nonatomic, strong) id acceptedSender;
@property (nonatomic, strong) id cancelledSender;
@end

@implementation PBBranchTestSheet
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
	PBPresentedBranchSheet = self;
}
@end

@interface PBCreateBranchSheetTests : XCTestCase
@end

@implementation PBCreateBranchSheetTests

- (void)tearDown
{
	PBPresentedBranchSheet = nil;
	[super tearDown];
}

- (PBBranchTestSheet *)sheetWithRef:(id<PBGitRefish>)ref
{
	PBGitWindowController *controller = [PBGitWindowController new];
	PBBranchTestSheet *sheet = [[PBBranchTestSheet alloc] initWithWindowController:controller atRefish:ref];
	sheet.testRepository = [PBBranchTestRepository new];
	(void)sheet.window;
	return sheet;
}

- (void)testNibOutletsActionsAndCheckoutBinding
{
	PBBranchTestSheet *sheet = [self sheetWithRef:[PBGitRef refFromString:@"refs/heads/main"]];
	XCTAssertNotNil(sheet.window);
	XCTAssertNotNil(sheet.branchNameField);
	XCTAssertNotNil(sheet.errorMessageField);

	NSButton *checkout = nil;
	NSMutableSet<NSString *> *actions = [NSMutableSet set];
	for (NSView *view in sheet.window.contentView.subviews) {
		if ([view isKindOfClass:NSButton.class]) {
			NSButton *button = (NSButton *)view;
			if (button.target == sheet && button.action)
				[actions addObject:NSStringFromSelector(button.action)];
			if ([button.title isEqualToString:@"Checkout branch"])
				checkout = button;
		}
	}
	XCTAssertEqualObjects(actions, ([NSSet setWithArray:@[ @"createBranch:", @"closeCreateBranchSheet:" ]]));
	XCTAssertNotNil(checkout);
	sheet.shouldCheckoutBranch = YES;
	XCTAssertEqual(checkout.state, NSControlStateValueOn);
	sheet.shouldCheckoutBranch = NO;
	XCTAssertEqual(checkout.state, NSControlStateValueOff);
}

- (void)testBeginningWithRemoteBranchPresetsItsNameAndCheckoutPreference
{
	PBGitRef *ref = [PBGitRef refFromString:@"refs/remotes/origin/feature/topic"];
	PBBranchTestSheet *sheet = [self sheetWithRef:ref];
	sheet.errorMessageField.stringValue = @"old error";

	[sheet beginCreateBranchSheetAtRefish:ref completionHandler:nil];

	XCTAssertEqual(PBPresentedBranchSheet, sheet);
	XCTAssertEqualObjects(sheet.branchNameField.stringValue, @"feature/topic");
	XCTAssertEqualObjects(sheet.errorMessageField.stringValue, @"");
	XCTAssertEqual(sheet.shouldCheckoutBranch, [PBGitDefaults shouldCheckoutBranch]);
}

- (void)testAnEqualButDistinctRefTypeDoesNotPresetTheName
{
	PBBranchEqualTypeRef *ref = [PBBranchEqualTypeRef new];
	ref.refishType = [NSMutableString stringWithString:kGitXRemoteBranchType];
	XCTAssertNotEqual(ref.refishType, kGitXRemoteBranchType);
	PBBranchTestSheet *sheet = [self sheetWithRef:ref];
	sheet.branchNameField.stringValue = @"original";
	[sheet beginCreateBranchSheetAtRefish:ref completionHandler:nil];
	XCTAssertEqualObjects(sheet.branchNameField.stringValue, @"original");
}

- (void)testRemoteWithoutShortNameLeavesTheNameAlone
{
	PBBranchNilShortNameRef *ref = [PBBranchNilShortNameRef new];
	PBBranchTestSheet *sheet = [self sheetWithRef:ref];
	sheet.branchNameField.stringValue = @"original";
	[sheet beginCreateBranchSheetAtRefish:ref completionHandler:nil];
	XCTAssertEqualObjects(sheet.branchNameField.stringValue, @"original");
}

- (void)testInitializerRejectsMissingInputs
{
	PBGitWindowController *controller = [PBGitWindowController new];
	PBGitRef *ref = [PBGitRef refFromString:@"refs/heads/main"];
	XCTAssertThrowsSpecificNamed([[PBBranchTestSheet alloc] initWithWindowController:nil atRefish:ref], NSException, NSInternalInconsistencyException);
	XCTAssertThrowsSpecificNamed([[PBBranchTestSheet alloc] initWithWindowController:controller atRefish:nil], NSException, NSInternalInconsistencyException);
}

- (void)testValidationAndActions
{
	PBBranchTestSheet *sheet = [self sheetWithRef:[PBGitRef refFromString:@"refs/heads/main"]];
	sheet.branchNameField.stringValue = @"feature";
	id sender = [NSObject new];

	[sheet createBranch:sender];
	XCTAssertEqualObjects(sheet.testRepository.checkedName, @"refs/heads/feature");
	XCTAssertEqualObjects(sheet.errorMessageField.stringValue, @"Invalid name");
	XCTAssertFalse(sheet.errorMessageField.isHidden);
	XCTAssertNil(sheet.acceptedSender);

	sheet.testRepository.validName = YES;
	sheet.testRepository.existingRef = YES;
	[sheet createBranch:sender];
	XCTAssertEqualObjects(sheet.errorMessageField.stringValue, @"Branch already exists");
	XCTAssertNil(sheet.acceptedSender);

	sheet.testRepository.existingRef = NO;
	[sheet createBranch:sender];
	XCTAssertEqualObjects(sheet.selectedRef.ref, @"refs/heads/feature");
	XCTAssertEqual(sheet.acceptedSender, sender);
	[sheet closeCreateBranchSheet:sender];
	XCTAssertEqual(sheet.cancelledSender, sender);
}

- (void)testConcreteSheetValidatesThroughItsDocument
{
	PBBranchTestDocument *document = [PBBranchTestDocument new];
	document.testRepository = [PBBranchTestRepository new];
	PBGitWindowController *controller = [PBGitWindowController new];
	controller.document = document;
	PBGitRef *ref = [PBGitRef refFromString:@"refs/heads/main"];
	PBCreateBranchSheet *sheet = [[PBCreateBranchSheet alloc] initWithWindowController:controller atRefish:ref];
	(void)sheet.window;
	sheet.branchNameField.stringValue = @"feature";

	[sheet createBranch:nil];

	XCTAssertEqualObjects(document.testRepository.checkedName, @"refs/heads/feature");
	XCTAssertEqualObjects(sheet.errorMessageField.stringValue, @"Invalid name");
}

- (void)testMissingRepositoryDoesNotAcceptTheBranch
{
	PBGitWindowController *controller = [PBGitWindowController new];
	PBGitRef *ref = [PBGitRef refFromString:@"refs/heads/main"];
	PBCreateBranchSheet *sheet = [[PBCreateBranchSheet alloc] initWithWindowController:controller atRefish:ref];
	(void)sheet.window;
	sheet.branchNameField.stringValue = @"feature";

	[sheet createBranch:nil];

	XCTAssertEqualObjects(sheet.errorMessageField.stringValue, @"Invalid name");
}

- (void)testFactoryPreservesTheReceivingSubclass
{
	PBGitWindowController *controller = [PBGitWindowController new];
	PBGitRef *ref = [PBGitRef refFromString:@"refs/heads/main"];
	[PBBranchTestSheet beginSheetWithRefish:ref windowController:controller completionHandler:nil];
	XCTAssertTrue([PBPresentedBranchSheet isMemberOfClass:PBBranchTestSheet.class]);
	XCTAssertEqual([PBPresentedBranchSheet startRefish], ref);
}

@end
