//  PBGitXMessageSheet.h
//  GitX

#import <Cocoa/Cocoa.h>

#import "PBGitXMessageSheetCompatibility.h"

NS_ASSUME_NONNULL_BEGIN

@interface PBGitXMessageSheet : PBGitXMessageSheetCompatibility

- (void)beginMessageSheetWithMessageText:(nullable NSString *)message
								infoText:(nullable NSString *)info
					   completionHandler:(nullable RJSheetCompletionHandler)handler;

- (IBAction)closeMessageSheet:(nullable id)sender;

@end

@interface PBGitXMessageSheet (Factory)

+ (void)beginSheetWithMessage:(NSString *)message
						 info:(NSString *)info
			 windowController:(PBGitWindowController *)windowController;

+ (void)beginSheetWithError:(NSError *)error
		   windowController:(PBGitWindowController *)windowController;

+ (void)beginSheetWithMessage:(NSString *)message
						 info:(NSString *)info
			 windowController:(PBGitWindowController *)windowController
			completionHandler:(nullable RJSheetCompletionHandler)handler;

+ (void)beginSheetWithError:(NSError *)error
		   windowController:(PBGitWindowController *)windowController
		  completionHandler:(nullable RJSheetCompletionHandler)handler;

@end

NS_ASSUME_NONNULL_END
