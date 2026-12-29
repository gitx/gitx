//  PBSourceViewOtherRevItem.m
//  GitX

#import "PBSourceViewOtherRevItem.h"
#import "PBGitRevSpecifier.h"


@implementation PBSourceViewOtherRevItem

+ (instancetype)otherItemWithRevSpec:(PBGitRevSpecifier *)revSpecifier
{
	return [[self alloc] initWithTitle:[revSpecifier title] revSpecifier:revSpecifier];
}

- (NSString *)iconName
{
	return @"BranchTemplate";
}

@end
