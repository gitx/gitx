//  PBGitGradientBarView.h
//  GitX

#import <Cocoa/Cocoa.h>


@interface PBGitGradientBarView : NSView {
	NSGradient *gradient;
}

- (void)setTopShade:(float)topShade bottomShade:(float)bottomShade;
- (void)setTopColor:(NSColor *)topShade bottomColor:(NSColor *)bottomColor;

@end
