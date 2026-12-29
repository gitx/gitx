//  NSOutlineViewExit.h
//  GitX

#import <Cocoa/Cocoa.h>


@interface NSOutlineView (PBExpandParents)

- (void)PBExpandItem:(id)item expandParents:(BOOL)expand;
@end
