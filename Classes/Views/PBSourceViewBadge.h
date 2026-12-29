//  PBSourceViewBadge.h
//  GitX

#import <Cocoa/Cocoa.h>


@interface PBSourceViewBadge : NSObject {
}

+ (NSColor *)badgeColorForCell:(NSTableCellView *)cell;
+ (NSImage *)checkedOutBadgeForCell:(NSTableCellView *)cell;
+ (NSImage *)numericBadge:(NSInteger)number forCell:(NSTableCellView *)cell;

@end
