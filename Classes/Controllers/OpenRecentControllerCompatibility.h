#import <Cocoa/Cocoa.h>

NS_ASSUME_NONNULL_BEGIN

@interface PBOpenRecentControllerCompatibility : NSWindowController {
	IBOutlet NSSearchField *searchField;
	NSURL *selectedResult;
	IBOutlet NSTableView *resultViewer;
	NSMutableArray *currentResults;
	NSMutableArray *possibleResults;
}

@property (strong, nullable) NSMutableArray *currentResults;
@property (strong, nullable) NSMutableArray *possibleResults;
@property (nonatomic, readonly, nullable) NSTableView *pb_resultViewer;

- (void)pb_filterResults;
- (BOOL)pb_hasSelectedResult;
- (void)pb_clearSelectedResult;
- (NSUInteger)pb_currentResultsCount;
- (NSUInteger)pb_indexOfSelectedResult;
- (void)pb_selectResultAtIndex:(NSUInteger)index;
- (void)pb_selectAndRevealResultAtIndex:(NSUInteger)index;
- (void)openSelectedResult;

@end

NS_ASSUME_NONNULL_END
