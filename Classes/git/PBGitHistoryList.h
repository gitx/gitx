//  PBGitHistoryList.h
//  GitX

#import <Cocoa/Cocoa.h>


@class PBGitRepository;
@class PBGitRevSpecifier;
@class PBGitRef;
@class PBGitRevList;
@class PBGitHistoryGrapher;
@class GTOID;

@interface PBGitHistoryList : NSObject {
	__weak PBGitRepository *repository;

	PBGitRevList *projectRevList;
	PBGitRevList *currentRevList;

	GTOID *lastOID;
	NSSet *lastRefOIDs;
	NSInteger lastBranchFilter;
	PBGitRef *lastRemoteRef;
	BOOL resetCommits;
	BOOL shouldReloadProjectHistory;

	PBGitHistoryGrapher *grapher;
	NSOperationQueue *graphQueue;

	NSMutableArray *commits;
	BOOL isUpdating;
}

- (id)initWithRepository:(PBGitRepository *)repo;
- (void)forceUpdate;
- (void)updateHistory;
- (void)cleanup;

- (void)updateCommitsFromGrapher:(NSDictionary *)commitData;


@property PBGitRevList *projectRevList;
@property NSMutableArray *commits;
@property (readonly) NSArray *projectCommits;
@property (assign) BOOL isUpdating;

@end
