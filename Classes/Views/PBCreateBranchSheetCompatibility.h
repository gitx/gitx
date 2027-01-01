#import <Foundation/Foundation.h>
#import "PBGitRefish.h"

@class PBGitRepository;
@class RJModalRepoSheet;

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT BOOL PBCreateBranchSheetIsRemoteBranch(id<PBGitRefish> _Nullable ref);
FOUNDATION_EXPORT PBGitRepository *_Nullable PBCreateBranchSheetRepository(RJModalRepoSheet *sheet);

NS_ASSUME_NONNULL_END
