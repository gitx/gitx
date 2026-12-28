//  PBSourceViewFolderItem.h
//  GitX

#import <Cocoa/Cocoa.h>
#import "PBSourceViewItem.h"

NS_ASSUME_NONNULL_BEGIN

@interface PBSourceViewFolderItem : PBSourceViewItem

+ (instancetype)folderItemWithTitle:(NSString *)title;

@end

NS_ASSUME_NONNULL_END
