//  PBSourceViewGitRemoteBranchItem.m
//  GitX

#import "PBSourceViewGitRemoteBranchItem.h"
#import "PBGitRevSpecifier.h"

@implementation PBSourceViewGitRemoteBranchItem

+ (instancetype)remoteBranchItemWithRevSpec:(PBGitRevSpecifier *)revSpecifier
{
	return [[self alloc] initWithTitle:revSpecifier.description.lastPathComponent revSpecifier:revSpecifier];
}

- (NSString *)iconName
{
	return @"RemoteBranchTemplate";
}

@end
