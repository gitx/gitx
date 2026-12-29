//  NSApplication+GitXScripting.h
//  GitX

#import <Cocoa/Cocoa.h>


@interface NSApplication (GitXScripting)

- (void)showDiffScriptCommand:(NSScriptCommand *)command;
- (void)initRepositoryScriptCommand:(NSScriptCommand *)command;
- (void)cloneRepositoryScriptCommand:(NSScriptCommand *)command;

@end
