//  PBSourceViewGitBranchItem.m
//  GitX

#import "PBSourceViewGitBranchItem.h"
#import "PBGitRevSpecifier.h"

@implementation PBSourceViewGitBranchItem

+ (instancetype)branchItemWithRevSpec:(PBGitRevSpecifier *)revSpecifier
{
	return [[self alloc] initWithTitle:[[revSpecifier description] lastPathComponent] revSpecifier:revSpecifier];
}

- (NSString *)iconName
{
	return @"BranchTemplate";
}

@end
