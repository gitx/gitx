//  PBQLOutlineView.m
//  GitX

#import "PBQLOutlineView.h"
#import "PBGitTree.h"

// Preserve dynamically typed drag items and legacy selection index semantics.
@implementation PBQLOutlineView (LegacyInteractions)
- (BOOL)outlineView:(NSOutlineView *)outlineView writeItems:(NSArray *)items toPasteboard:(NSPasteboard *)pb
{
	NSMutableArray *fileNames = [NSMutableArray array];
	for (id tree in items)
		[fileNames addObject:[[[tree representedObject] path] pathExtension]];

	[pb declareTypes:[NSArray arrayWithObject:NSFilesPromisePboardType] owner:self];
	[pb setPropertyList:fileNames forType:NSFilesPromisePboardType];

	return YES;
}

- (NSArray *)outlineView:(NSOutlineView *)outlineView namesOfPromisedFilesDroppedAtDestination:(NSURL *)dropDestination forDraggedItems:(NSArray *)items
{
	NSMutableArray *fileNames = [NSMutableArray array];
	for (id obj in items) {
		PBGitTree *tree = [obj representedObject];
		[fileNames addObject:[tree path]];
		[tree saveToFolder:[dropDestination path]];
	}
	return fileNames;
}

- (NSMenu *)menuForEvent:(NSEvent *)theEvent
{
	if ([theEvent type] == NSEventTypeRightMouseDown) {
		// get the current selections for the outline view.
		NSIndexSet *selectedRowIndexes = [self selectedRowIndexes];

		// select the row that was clicked before showing the menu for the event
		NSPoint mousePoint = [self convertPoint:[theEvent locationInWindow] fromView:nil];
		NSInteger row = [self rowAtPoint:mousePoint];

		// figure out if the row that was just clicked on is currently selected
		if ([selectedRowIndexes containsIndex:row] == NO) {
			NSIndexSet *index = [NSIndexSet indexSetWithIndex:row];
			[self selectRowIndexes:index byExtendingSelection:NO];
		}
	}

	return [self.controller contextMenuForTreeView];
}
@end
