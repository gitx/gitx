//  PBCreateBranchSheet.m
//  GitX

#import "PBCreateBranchSheet.h"
#import "PBGitRepository.h"
#import "PBGitDefaults.h"
#import "PBGitCommit.h"
#import "PBGitRef.h"
#import "PBGitWindowController.h"
#import "PBGitRepositoryDocument.h"
#import "PBCreateBranchSheetCompatibility.h"

BOOL PBCreateBranchSheetIsRemoteBranch(id<PBGitRefish> ref)
{
	return [ref refishType] == kGitXRemoteBranchType;
}

PBGitRepository *PBCreateBranchSheetRepository(RJModalRepoSheet *sheet)
{
	return sheet.repository;
}

@interface PBCreateBranchSheet (FactoryInitializer)
- (instancetype)initWithWindowController:(PBGitWindowController *)windowController atRefish:(id<PBGitRefish>)ref;
- (void)beginCreateBranchSheetAtRefish:(id<PBGitRefish>)ref completionHandler:(nullable RJSheetCompletionHandler)handler;
@end

@implementation PBCreateBranchSheet (Factory)

#pragma mark -
#pragma mark PBCreateBranchSheet

+ (void)beginSheetWithRefish:(id<PBGitRefish>)ref windowController:(PBGitWindowController *)windowController
{
	[self beginSheetWithRefish:ref windowController:windowController completionHandler:nil];
}

+ (void)beginSheetWithRefish:(id<PBGitRefish>)ref windowController:(PBGitWindowController *)windowController completionHandler:(RJSheetCompletionHandler)handler
{
	PBCreateBranchSheet *sheet = [[self alloc] initWithWindowController:windowController atRefish:ref];
	[sheet beginCreateBranchSheetAtRefish:ref completionHandler:handler];
}


- (id)initWithWindowController:(PBGitWindowController *)windowController atRefish:(id<PBGitRefish>)ref
{
	NSParameterAssert(windowController != nil);
	NSParameterAssert(ref != nil);

	self = [self initWithWindowNibName:@"PBCreateBranchSheet" windowController:windowController];
	if (!self)
		return nil;

	self.startRefish = ref;

	return self;
}

@end
