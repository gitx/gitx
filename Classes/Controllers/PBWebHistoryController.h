//  PBWebGitController.h
//  GitTest

#import <Cocoa/Cocoa.h>
#import "PBWebController.h"

#import "PBGitCommit.h"
#import "PBGitHistoryController.h"


@class GTOID;


@interface PBWebHistoryController : PBWebController {
	__weak IBOutlet PBGitHistoryController *historyController;

	GTOID *currentOID;
	NSString *diff;
}

- (void)sendKey:(NSString *)key;

@property (readonly) NSString *diff;

@end
