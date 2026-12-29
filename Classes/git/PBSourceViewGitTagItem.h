//  PBSourceViewGitTagItem.h
//  GitX

#import <Cocoa/Cocoa.h>
#import "PBSourceViewItem.h"

@interface PBSourceViewGitTagItem : PBSourceViewItem

+ (instancetype)tagItemWithRevSpec:(PBGitRevSpecifier *)revSpecifier;

@end
