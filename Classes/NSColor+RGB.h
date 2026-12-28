//  NSColor+RGB.h
//  GitX

#import <Cocoa/Cocoa.h>

NS_ASSUME_NONNULL_BEGIN

@interface NSColor (RGB)

+ (NSColor *)colorWithR:(uint8_t)r G:(uint8_t)g B:(uint8_t)b;

@end

NS_ASSUME_NONNULL_END
