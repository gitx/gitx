//  PBGitRevisionCell.h
//  GitX

#import <Cocoa/Cocoa.h>
#import "PBGitGrapher.h"
#import "PBGraphCellInfo.h"
#import "PBGitHistoryController.h"

NS_ASSUME_NONNULL_BEGIN

@interface PBGitRevisionCell : NSTableCellView {
	PBGitCommit *objectValue;
	PBGraphCellInfo *cellInfo;
	__weak IBOutlet PBGitHistoryController *controller;
}

- (int)indexAtX:(CGFloat)x;
- (NSRect)rectAtIndex:(int)index;
- (void)drawLabelAtIndex:(int)index inRect:(NSRect)rect;

@property (strong) PBGitCommit *objectValue;

@end

NS_ASSUME_NONNULL_END
