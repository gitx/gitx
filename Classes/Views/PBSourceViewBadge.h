//  PBSourceViewBadge.h
//  GitX

#import <Cocoa/Cocoa.h>

NS_ASSUME_NONNULL_BEGIN

@interface PBSourceViewBadge : NSObject

+ (NSColor *)badgeColorForCell:(NSTableCellView *)cell;
+ (NSImage *)checkedOutBadgeForCell:(NSTableCellView *)cell;
+ (NSImage *)numericBadge:(NSInteger)number forCell:(NSTableCellView *)cell;

@end

NS_ASSUME_NONNULL_END
