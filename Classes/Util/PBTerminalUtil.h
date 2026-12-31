#import "PBTerminalUtilCompatibility.h"

NS_ASSUME_NONNULL_BEGIN

@interface PBTerminalUtil : PBTerminalUtilCompatibility

+ (nullable NSString *)nameForHandler:(nullable NSString *)bundleIdentifier;
+ (BOOL)handlerSupportsTabs:(nullable NSString *)bundleIdentifier;
+ (PBTerminalSessionPlan)sessionPlanWhenRunning:(BOOL)running hasOpenWindow:(BOOL)hasOpenWindow openAsTab:(BOOL)openAsTab;

@end

NS_ASSUME_NONNULL_END
