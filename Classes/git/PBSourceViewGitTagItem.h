//  PBSourceViewGitTagItem.h
//  GitX

#import <Cocoa/Cocoa.h>
#import "PBSourceViewItem.h"

NS_ASSUME_NONNULL_BEGIN

@interface PBSourceViewGitTagItem : PBSourceViewItem

+ (instancetype)tagItemWithRevSpec:(PBGitRevSpecifier *)revSpecifier;

@end

NS_ASSUME_NONNULL_END
