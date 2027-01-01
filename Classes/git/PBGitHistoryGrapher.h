//  PBGitHistoryGrapher.h
//  GitX

#import <Cocoa/Cocoa.h>
#import "PBGitHistoryGrapherDelegate.h"

@class GTOID;
@class PBGitCommit;

NS_ASSUME_NONNULL_BEGIN

@interface PBGitHistoryGrapher : NSObject

- (instancetype)initWithBaseCommits:(NSSet<GTOID *> *)commits viewAllBranches:(BOOL)viewAll queue:(NSOperationQueue *)queue delegate:(nullable id<PBGitHistoryGrapherDelegate>)theDelegate;
- (void)graphCommits:(nullable NSArray<PBGitCommit *> *)revList;

@end

NS_ASSUME_NONNULL_END
