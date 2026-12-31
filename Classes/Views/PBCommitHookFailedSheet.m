//  PBCommitHookFailedSheet.m
//  GitX

#import "PBCommitHookFailedSheet.h"
@interface PBCommitHookFailedSheet (FactoryInitializer)
- (instancetype)initWithWindowNibName:(NSString *)windowNibName andController:(PBGitCommitController *)controller;
@end

// Objective-C allocation preserves factory dispatch to subclasses.
@implementation PBCommitHookFailedSheet (Factory)
+ (void)beginWithMessageText:(NSString *)message
					infoText:(NSString *)info
			commitController:(PBGitCommitController *)controller
		   completionHandler:(RJSheetCompletionHandler)handler;
{
	PBCommitHookFailedSheet *sheet = [[self alloc] initWithWindowNibName:@"PBCommitHookFailedSheet"
														   andController:controller];
	[sheet beginMessageSheetWithMessageText:message
								   infoText:info
						  completionHandler:handler];
}

@end
