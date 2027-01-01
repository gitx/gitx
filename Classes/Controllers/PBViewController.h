//  PBViewController.h
//  GitX

#import <Cocoa/Cocoa.h>

@class PBGitRepository;
@class PBGitWindowController;

NS_ASSUME_NONNULL_BEGIN

@interface PBViewController : NSViewController

@property (nonatomic, weak, readonly, nullable) PBGitRepository *repository;
@property (weak, readonly, nullable) PBGitWindowController *windowController;
@property (copy, nullable) NSString *status;
@property (assign) BOOL isBusy;

- (instancetype)initWithRepository:(nullable PBGitRepository *)theRepository superController:(nullable PBGitWindowController *)controller;

/* closeView is called when the repository window will be closed */
- (void)closeView;

/* Updateview is called every time it is loaded into the main view */
- (void)updateView;

- (nullable NSResponder *)firstResponder;
- (IBAction)refresh:(nullable id)sender;

@end

NS_ASSUME_NONNULL_END
