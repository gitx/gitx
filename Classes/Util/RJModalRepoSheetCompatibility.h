#import <Cocoa/Cocoa.h>

@class PBGitRepository;
@class PBGitRepositoryDocument;
@class PBGitWindowController;

NS_ASSUME_NONNULL_BEGIN

typedef void (^RJSheetCompletionHandler)(id sheet, NSModalResponse returnCode);

@interface RJModalRepoSheetCompatibility : NSWindowController

@property (strong) PBGitWindowController *windowController;
@property (assign) PBGitRepositoryDocument *document;
@property (readonly) PBGitRepository *repository;
@property (copy, nullable) RJSheetCompletionHandler completionHandler;

- (instancetype)initWithWindowNibName:(NSString *)windowNibName windowController:(PBGitWindowController *)windowController;
- (instancetype)initWithWindowNibName:(NSString *)windowNibName;
- (instancetype)init NS_UNAVAILABLE;

- (void)pb_presentWithCompletionHandler:(void (^)(NSModalResponse))handler;
- (void)pb_endWithReturnCode:(NSModalResponse)returnCode;

@end

NS_ASSUME_NONNULL_END
