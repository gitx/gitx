//  PBCommitList.h
//  GitX

#import <Cocoa/Cocoa.h>
#import <WebKit/WebView.h>

@class PBGitHistoryController;
@class PBWebHistoryController;
@class PBHistorySearchController;

@interface PBCommitList : NSTableView {
	__weak IBOutlet WebView *webView;
	__weak IBOutlet PBWebHistoryController *webController;
	__weak IBOutlet PBGitHistoryController *controller;
	__weak IBOutlet PBHistorySearchController *searchController;

	BOOL useAdjustScroll;
	NSPoint mouseDownPoint;
}

@property (readonly) NSPoint mouseDownPoint;
@property (assign) BOOL useAdjustScroll;

@end
