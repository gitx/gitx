//  PBSourceViewGitBranchItem.h
//  GitX

#import <Cocoa/Cocoa.h>
#import "PBSourceViewItem.h"

@interface PBSourceViewGitBranchItem : PBSourceViewItem

+ (instancetype)branchItemWithRevSpec:(PBGitRevSpecifier *)revSpecifier;

@end
