//  PBSidebarTableViewCell.h
//  GitX

#import <Cocoa/Cocoa.h>

NS_ASSUME_NONNULL_BEGIN

@interface PBSidebarTableViewCell : NSTableCellView

@property (assign, nonatomic) BOOL isCheckedOut;
@property (assign, nonatomic) BOOL isLocked;
@property (assign, nonatomic) BOOL isUnavailable;

@end

NS_ASSUME_NONNULL_END
