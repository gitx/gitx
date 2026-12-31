//  PBCommitHookFailedSheet.h
//  GitX

#import <Cocoa/Cocoa.h>

#import "PBGitCommitController.h"
#import "PBGitXMessageSheet.h"

NS_ASSUME_NONNULL_BEGIN

@interface PBCommitHookFailedSheet : PBGitXMessageSheet

- (IBAction)forceCommit:(nullable id)sender;

@property (nonatomic, strong, nullable) PBGitCommitController *commitController;

@end

@interface PBCommitHookFailedSheet (Factory)

+ (void)beginWithMessageText:(NSString *)message
					infoText:(NSString *)info
			commitController:(PBGitCommitController *)controller
		   completionHandler:(nullable RJSheetCompletionHandler)handler;

@end

NS_ASSUME_NONNULL_END
