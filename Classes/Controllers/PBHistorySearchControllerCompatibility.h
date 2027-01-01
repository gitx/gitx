//  PBHistorySearchControllerCompatibility.h
//  GitX

#import <Cocoa/Cocoa.h>
#import "PBHistorySearchMode.h"

@class PBGitHistoryController;
@class PBTask;

NS_ASSUME_NONNULL_BEGIN

@interface PBHistorySearchControllerCompatibility : NSObject {
	PBHistorySearchMode searchMode;
	NSIndexSet *results;
	NSTimer *searchTimer;
	PBTask *backgroundSearchTask;
	NSPanel *rewindPanel;
}

@property (weak, nullable) IBOutlet PBGitHistoryController *historyController;
@property (weak, nullable) IBOutlet NSArrayController *commitController;

@property (weak, nullable) IBOutlet NSSearchField *searchField;
@property (weak, nullable) IBOutlet NSSegmentedControl *stepper;
@property (weak, nullable) IBOutlet NSTextField *numberOfMatchesField;
@property (weak, nullable) IBOutlet NSProgressIndicator *progressIndicator;

@property PBHistorySearchMode searchMode;


- (void)clearSearch;
- (void)startBasicSearch;
- (void)startBackgroundSearch;
- (void)selectIndex:(NSUInteger)index;
- (void)showSearchRewindPanelReverse:(BOOL)isReversed;
- (NSUInteger)pb_resultCount;
- (BOOL)pb_containsResult:(NSUInteger)index;
- (NSUInteger)pb_selectedRow;
- (NSUInteger)pb_firstResult;
- (NSUInteger)pb_lastResult;
- (NSUInteger)pb_resultAfter:(NSUInteger)index;
- (NSUInteger)pb_resultBefore:(NSUInteger)index;
- (void)pb_setSearchStringAndClick:(id)searchString;

@end

NSInteger PBHistorySearchSenderTag(id _Nullable sender);
NSInteger PBHistorySearchSelectedSegment(id _Nullable sender);

NS_ASSUME_NONNULL_END
