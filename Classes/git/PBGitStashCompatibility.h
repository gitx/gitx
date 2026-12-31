//  PBGitStashCompatibility.h
//  GitX

#import <Foundation/Foundation.h>
#import <ObjectiveGit/ObjectiveGit.h>

@class PBGitCommit;
@class PBGitRepository;

NS_ASSUME_NONNULL_BEGIN

GTCommit *_Nullable PBGitStashLookupCommit(PBGitRepository *_Nullable repo, GTOID *_Nullable stashOID);
NSArray<GTCommit *> *_Nullable PBGitStashParents(GTCommit *_Nullable commit);
GTCommit *_Nullable PBGitStashParentCommit(NSArray<GTCommit *> *_Nullable parents, NSUInteger index);
PBGitCommit *PBGitStashWrapCommit(PBGitRepository *_Nullable repo, GTCommit *_Nullable commit);

NS_ASSUME_NONNULL_END
