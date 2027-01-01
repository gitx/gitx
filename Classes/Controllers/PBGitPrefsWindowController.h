#import "PBGitPrefsWindowControllerCompatibility.h"

NS_ASSUME_NONNULL_BEGIN

@interface PBGitPrefsWindowController : PBGitPrefsWindowControllerCompatibility
- (IBAction)cancelOperation:(nullable id)sender;
@end

@interface PBGitPrefsWindowController (Factory)
+ (void)showPrefsForRepository:(nullable PBGitRepository *)repository;
@end

NS_ASSUME_NONNULL_END
