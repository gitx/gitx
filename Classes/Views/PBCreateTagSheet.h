//  PBCreateTagSheet.h
//  GitX

#import <Cocoa/Cocoa.h>

#import "PBGitRefish.h"
#import "RJModalRepoSheet.h"

@class PBGitRepository;

NS_ASSUME_NONNULL_BEGIN

@interface PBCreateTagSheet : RJModalRepoSheet

- (IBAction)createTag:(nullable id)sender;
- (IBAction)closeCreateTagSheet:(nullable id)sender;

@property (nonatomic, strong, nullable) id<PBGitRefish> targetRefish;

@property (nonatomic, weak, nullable) IBOutlet NSTextField *tagNameField;
@property (nonatomic, strong, nullable) IBOutlet NSTextView *tagMessageText;
@property (nonatomic, weak, nullable) IBOutlet NSTextField *errorMessageField;

@end

@interface PBCreateTagSheet (Factory)
+ (void)beginSheetWithRefish:(nullable id<PBGitRefish>)refish windowController:(PBGitWindowController *)windowController completionHandler:(nullable RJSheetCompletionHandler)handler;
@end

NS_ASSUME_NONNULL_END
