#import "PBGitRepositoryDocumentCompatibility.h"

NS_ASSUME_NONNULL_BEGIN

@interface PBGitRepositoryDocument : PBGitRepositoryDocumentCompatibility
- (IBAction)showCommitView:(nullable id)sender;
- (IBAction)showHistoryView:(nullable id)sender;
@end

NS_ASSUME_NONNULL_END
