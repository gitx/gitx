//  PBSourceViewGitTagItem.m
//  GitX

#import "PBSourceViewGitTagItem.h"
#import "PBGitRevSpecifier.h"

@implementation PBSourceViewGitTagItem

+ (instancetype)tagItemWithRevSpec:(PBGitRevSpecifier *)revSpecifier
{
	return [[self alloc] initWithTitle:[[revSpecifier description] lastPathComponent] revSpecifier:revSpecifier];
}

- (NSString *)iconName
{
	return @"TagTemplate";
}

@end
