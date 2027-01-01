//  GLFileView.h
//  GitX

#import <Cocoa/Cocoa.h>
#import <MGScopeBar/MGScopeBarDelegateProtocol.h>

#import "PBWebController.h"

@class PBGitHistoryController;

@interface GLFileView : PBWebController <MGScopeBarDelegate> {
	__weak IBOutlet PBGitHistoryController *historyController;
	__weak IBOutlet MGScopeBar *typeBar;
	NSMutableArray *groups;
	__weak IBOutlet NSView *accessoryView;
	__weak IBOutlet NSSplitView *fileListSplitView;
}

- (void)showFile;
- (void)didLoad;
- (NSString *)parseBlame:(NSString *)txt;
- (NSString *)escapeHTML:(NSString *)txt;

@property NSMutableArray *groups;

@end
