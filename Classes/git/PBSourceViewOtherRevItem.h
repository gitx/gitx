//  PBSourceViewOtherRevItem.h
//  GitX

#import <Cocoa/Cocoa.h>
#import "PBSourceViewItem.h"

@interface PBSourceViewOtherRevItem : PBSourceViewItem

+ (instancetype)otherItemWithRevSpec:(PBGitRevSpecifier *)revSpecifier;

@end
