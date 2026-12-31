//  PBWebHistoryControllerCompatibility.h
//  GitTest

#import <Cocoa/Cocoa.h>
#import "PBWebController.h"

#import "PBGitCommit.h"
#import "PBGitHistoryController.h"


@class GTOID;


NS_ASSUME_NONNULL_BEGIN

@interface PBWebHistoryControllerCompatibility : PBWebController {
	__weak IBOutlet PBGitHistoryController *historyController;

	GTOID *currentOID;
	NSString *diff;
}

- (void)sendKey:(NSString *)key;

@property (readonly, nullable) NSString *diff;
@property (nonatomic) NSUInteger signatureDetailsGeneration;

- (BOOL)pb_matchesOID:(nullable id)oid;
- (BOOL)pb_finishedLoading;
- (void)pb_showFirstCommit:(id)commits;
- (void)pb_showMultipleSelection;

@end

NSUInteger PBWebHistoryCommitCount(id commits);
NSObject *_Nullable PBWebHistoryCommitOID(id _Nullable commit);
NSObject *_Nullable PBWebHistorySignatureDetails(id _Nullable commit);
void PBWebHistoryShowSignatureDetails(PBWebHistoryControllerCompatibility *controller, id _Nullable details);
void PBWebHistoryShowSummary(PBWebHistoryControllerCompatibility *controller, id _Nullable summary);
void PBWebHistoryEnableFeatures(PBWebHistoryControllerCompatibility *controller);

NS_ASSUME_NONNULL_END
