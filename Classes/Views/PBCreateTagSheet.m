//  PBCreateTagSheet.m
//  GitX

#import "PBCreateTagSheet.h"
@interface PBCreateTagSheet (FactoryInitializer)
- (void)beginCreateTagSheetAtRefish:(id<PBGitRefish>)refish completionHandler:(RJSheetCompletionHandler)handler;
@end

// Objective-C allocation preserves factory dispatch to subclasses.
@implementation PBCreateTagSheet (Factory)
+ (void)beginSheetWithRefish:(id<PBGitRefish>)refish windowController:(PBGitWindowController *)windowController completionHandler:(RJSheetCompletionHandler)handler
{
	PBCreateTagSheet *sheet = [[self alloc] initWithWindowNibName:@"PBCreateTagSheet" windowController:windowController];
	[sheet beginCreateTagSheetAtRefish:refish completionHandler:handler];
}

@end
