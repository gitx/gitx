//  PBSourceViewOtherRevItem.h
//  GitX

#import <Cocoa/Cocoa.h>
#import "PBSourceViewItem.h"

NS_ASSUME_NONNULL_BEGIN

@interface PBSourceViewOtherRevItem : PBSourceViewItem

+ (instancetype)otherItemWithRevSpec:(PBGitRevSpecifier *)revSpecifier;

@end

NS_ASSUME_NONNULL_END
