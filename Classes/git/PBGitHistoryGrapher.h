//  PBGitHistoryGrapher.h
//  GitX

#import <Cocoa/Cocoa.h>


#define kCurrentQueueKey @"kCurrentQueueKey"
#define kNewCommitsKey @"kNewCommitsKey"


@class PBGitGrapher;

@protocol PBGitHistoryGrapherDelegate <NSObject>
- (void)updateCommitsFromGrapher:(NSDictionary *)commitData;
- (void)finishedGraphing;
@end


@interface PBGitHistoryGrapher : NSObject {
	__weak id<PBGitHistoryGrapherDelegate> delegate;
	NSOperationQueue *currentQueue;

	NSMutableSet *searchOIDs;
	PBGitGrapher *grapher;
	BOOL viewAllBranches;
}

- (instancetype)initWithBaseCommits:(NSSet *)commits viewAllBranches:(BOOL)viewAll queue:(NSOperationQueue *)queue delegate:(id<PBGitHistoryGrapherDelegate>)theDelegate;
- (void)graphCommits:(NSArray *)revList;

@end
