//  PBGitSVRemoteBranchItem.h
//  GitX

#import <Cocoa/Cocoa.h>
#import "PBSourceViewItem.h"

@interface PBSourceViewGitRemoteBranchItem : PBSourceViewItem

+ (instancetype)remoteBranchItemWithRevSpec:(PBGitRevSpecifier *)revSpecifier;

@end
