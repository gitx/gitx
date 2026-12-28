//  PBSourceViewOtherRevItem.m
//  GitX

#import "PBSourceViewOtherRevItem.h"
#import "PBGitRevSpecifier.h"

// Objective-C allocation preserves factories called on Objective-C subclasses.
@implementation PBSourceViewOtherRevItem (Factory)

+ (instancetype)otherItemWithRevSpec:(PBGitRevSpecifier *)revSpecifier
{
	return [[self alloc] initWithTitle:[revSpecifier title] revSpecifier:revSpecifier];
}

@end
