//  PBSourceViewGitStashItem.h
//  GitX

#import <Cocoa/Cocoa.h>
#import "PBSourceViewItem.h"
#import "PBGitStash.h"

@interface PBSourceViewGitStashItem : PBSourceViewItem

+ (instancetype)itemWithStash:(PBGitStash *)stash;

@property (nonatomic, readonly) PBGitStash *stash;

@end
