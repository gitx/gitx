#import "PBSourceViewGitTagItem.h"
#import "PBGitRevSpecifier.h"

// Objective-C allocation preserves factories called on Objective-C subclasses.
@implementation PBSourceViewGitTagItem (Factory)

+ (instancetype)tagItemWithRevSpec:(PBGitRevSpecifier *)revSpecifier
{
	return [[self alloc] initWithTitle:[[revSpecifier description] lastPathComponent] revSpecifier:revSpecifier];
}

@end
