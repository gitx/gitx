//  RJModalRepoSheet.h
//  GitX

#import "RJModalRepoSheetCompatibility.h"

NS_ASSUME_NONNULL_BEGIN

@interface RJModalRepoSheet : RJModalRepoSheetCompatibility

- (void)beginSheetWithCompletionHandler:(nullable RJSheetCompletionHandler)handler;

/**
 * Temporarily hide the sheet.
 *
 * You must call -show afterward, or the initial completion handler will not be called.
 */
- (void)hide;

/**
 * Dismiss the sheet.
 *
 * This will cause the handler to be called with an NSModalResponseAbort code.
 */
- (void)dismiss;

/**
 * Redisplay a hidden sheet.
 */
- (void)show;

- (IBAction)acceptSheet:(nullable id)sender;
- (IBAction)cancelSheet:(nullable id)sender;

@end

NS_ASSUME_NONNULL_END
