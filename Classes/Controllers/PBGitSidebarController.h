#import "PBGitSidebarControllerCompatibility.h"

NS_ASSUME_NONNULL_BEGIN

@interface PBGitSidebarController : PBGitSidebarControllerCompatibility
- (void)selectAndRevealRef:(nullable PBGitRef *)ref;
@end

NS_ASSUME_NONNULL_END
