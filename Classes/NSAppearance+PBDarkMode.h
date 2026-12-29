//  NSAppearance+PBDarkMode.h
//  GitX

#import <Cocoa/Cocoa.h>

NS_ASSUME_NONNULL_BEGIN

extern NSString *const PBEffectiveAppearanceChanged;

@interface NSAppearance (PBDarkMode)
- (BOOL)isDarkMode;
@end

@interface NSApplication (PBDarkMode)
- (BOOL)isDarkMode;
- (void)registerObserverForAppearanceChanges:(id)observer;
@end

NS_ASSUME_NONNULL_END
