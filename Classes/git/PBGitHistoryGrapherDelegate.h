//  PBGitHistoryGrapherDelegate.h
//  GitX

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

#define kCurrentQueueKey @"kCurrentQueueKey"
#define kNewCommitsKey @"kNewCommitsKey"

@protocol PBGitHistoryGrapherDelegate <NSObject>
- (void)updateCommitsFromGrapher:(NSDictionary *)commitData;
- (void)finishedGraphing;
@end

NS_ASSUME_NONNULL_END
