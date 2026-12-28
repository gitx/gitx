//  PBGitGradientBarView.h
//  GitX

#import <Cocoa/Cocoa.h>

NS_ASSUME_NONNULL_BEGIN

@interface PBGitGradientBarView : NSView

- (void)setTopShade:(float)topShade bottomShade:(float)bottomShade;
- (void)setTopColor:(nullable NSColor *)topColor bottomColor:(nullable NSColor *)bottomColor;

@end

NS_ASSUME_NONNULL_END
