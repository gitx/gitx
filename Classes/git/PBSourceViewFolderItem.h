//  PBSourceViewFolderItem.h
//  GitX

#import <Cocoa/Cocoa.h>
#import "PBSourceViewItem.h"

@interface PBSourceViewFolderItem : PBSourceViewItem

+ (instancetype)folderItemWithTitle:(NSString *)title;

@end
