//  PBGitSidebarControllerCompatibility.h
//  GitX

#import <Cocoa/Cocoa.h>
#import "PBViewController.h"
#import "PBHistorySearchMode.h"

@class PBSourceViewItem;
@class PBGitHistoryController;
@class PBGitCommitController;

NS_ASSUME_NONNULL_BEGIN

@class PBGitRef;

@interface PBGitSidebarControllerCompatibility : PBViewController

- (void)selectStage;
- (void)selectCurrentBranch;

- (NSMenu *)menuForRow:(NSInteger)row;
- (void)menuNeedsUpdate:(NSMenu *)menu;

- (IBAction)fetchPullPushAction:(id)sender;

@property (readonly) NSMutableArray *items;
@property (readonly, nullable) PBSourceViewItem *remotes;
@property (readonly, nullable) NSOutlineView *sourceView;
@property (readonly, nullable) NSView *sourceListControlsView;

- (nullable NSObject *)pb_itemForRef:(nullable id)ref;
- (nullable NSObject *)pb_currentSelectedItem;
- (void)pb_expandItem:(id)item;
- (void)pb_reloadOutline;
- (NSInteger)pb_rowForItem:(nullable id)item;
- (void)pb_setRestoringSelection:(BOOL)restoring;
- (void)pb_selectRow:(NSInteger)row;
- (void)pb_scrollRow:(NSInteger)row;
- (BOOL)pb_shouldKeepHistoryForRef:(nullable id)ref;
- (void)pb_logKeepingHistoryOfRef:(nullable id)ref;
- (void)pb_showHistoryOfItem:(id)item;
- (void)updateActionMenu;
- (void)updateRemoteControls;
- (NSInteger)pb_rootCount;
- (nullable NSObject *)pb_rootChild:(NSInteger)index;

@end

BOOL PBSidebarIsGroupItem(id _Nullable item);
BOOL PBSidebarIsUncollapsible(id _Nullable item);
NSInteger PBSidebarChildCount(id _Nullable item);
NSObject *_Nullable PBSidebarChildAtIndex(id item, NSInteger index);
NSObject *_Nullable PBSidebarItemTitle(id _Nullable item);

NS_ASSUME_NONNULL_END
