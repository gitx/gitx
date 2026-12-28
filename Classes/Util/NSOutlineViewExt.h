//  NSOutlineViewExit.h
//  GitX

#import <Cocoa/Cocoa.h>

NS_ASSUME_NONNULL_BEGIN

@interface NSOutlineView (PBExpandParents)

- (void)PBExpandItem:(nullable id)item expandParents:(BOOL)expand;
@end

NS_ASSUME_NONNULL_END
