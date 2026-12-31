//  PBViewController.m
//  GitX

#import "PBViewController.h"

@interface PBViewController (CompatibilityProperties)
- (void)initializeRepository:(nullable PBGitRepository *)repository windowController:(nullable PBGitWindowController *)windowController;
@end

@implementation PBViewController (CompatibilityInitializer)

- (id)initWithRepository:(PBGitRepository *)theRepository superController:(PBGitWindowController *)controller
{
	NSString *nibName = [[[self class] description] stringByReplacingOccurrencesOfString:@"Controller"
																			  withString:@"View"];
	self = [self initWithNibName:nibName bundle:nil];
	if (!self) return nil;
	[self initializeRepository:theRepository windowController:controller];
	return self;
}

@end
