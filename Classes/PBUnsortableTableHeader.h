//  PBUnsortableTableHeader.h
//  GitX

#import <Cocoa/Cocoa.h>


@interface PBUnsortableTableHeader : NSTableHeaderView {
	IBOutlet NSArrayController *controller;
	int clickCount;
	NSInteger columnIndex;
}

@end
