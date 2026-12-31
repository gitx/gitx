//  PBWebDiffController.h
//  GitX

#import <Cocoa/Cocoa.h>
#import "PBWebController.h"
#import "PBDiffWindowController.h"

NS_ASSUME_NONNULL_BEGIN

@interface PBWebDiffController : PBWebController

- (void)showDiff:(nullable NSString *)diff;
@end

NS_ASSUME_NONNULL_END
