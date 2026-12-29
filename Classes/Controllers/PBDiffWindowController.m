//  PBDiffWindowController.m
//  GitX

#import "PBDiffWindowController.h"
#import "PBGitRepository.h"
#import "PBGitCommit.h"
#import "PBGitDefaults.h"


@implementation PBDiffWindowController

+ (void)showDiff:(NSString *)diff
{
	PBDiffWindowController *diffController = [[self alloc] initWithDiff:diff];
	[diffController showWindow:self];
}

+ (void)showDiffWindowWithFiles:(NSArray *)filePaths fromCommit:(PBGitCommit *)startCommit diffCommit:(PBGitCommit *)diffCommit
{
	NSParameterAssert(startCommit != nil);
	NSString *diff = [startCommit.repository performDiff:startCommit against:diffCommit forFiles:filePaths];

	[PBDiffWindowController showDiff:[diff copy]];
}

- (id)initWithDiff:(NSString *)aDiff
{
	self = [super initWithWindowNibName:@"PBDiffWindow"];
	if (!self) return nil;

	_diff = aDiff;

	return self;
}


@end
