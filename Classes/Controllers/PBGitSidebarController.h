//  PBGitSidebar.h
//  GitX

#import <Cocoa/Cocoa.h>
#import "PBViewController.h"
#import "PBHistorySearchMode.h"

@class PBSourceViewItem;
@class PBGitHistoryController;
@class PBGitCommitController;

NS_ASSUME_NONNULL_BEGIN

@class PBGitRef;

@interface PBGitSidebarController : PBViewController

- (void)selectStage;
- (void)selectCurrentBranch;

- (NSMenu *)menuForRow:(NSInteger)row;
- (void)menuNeedsUpdate:(NSMenu *)menu;

- (IBAction)fetchPullPushAction:(id)sender;

@property (readonly) NSMutableArray *items;
@property (readonly) PBSourceViewItem *remotes;
@property (readonly) NSOutlineView *sourceView;
@property (readonly) NSView *sourceListControlsView;

- (void)selectAndRevealRef:(PBGitRef *)ref;

@end

NS_ASSUME_NONNULL_END
