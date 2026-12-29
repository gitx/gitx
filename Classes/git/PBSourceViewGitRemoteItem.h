//  PBSourceViewGitRemoteItem.h
//  GitX

#import <Cocoa/Cocoa.h>
#import "PBSourceViewItem.h"

@interface PBSourceViewGitRemoteItem : PBSourceViewItem

+ (instancetype)remoteItemWithTitle:(NSString *)title;

@end
